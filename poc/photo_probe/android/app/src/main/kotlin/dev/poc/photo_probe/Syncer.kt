package dev.poc.photo_probe

import android.Manifest.permission.*
import android.content.ContentResolver
import android.content.Context
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.database.Cursor
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.provider.MediaStore.MediaColumns as M

class Syncer(private val ctx: Context, private val s: Store) {
    private fun has(p: String) = ctx.checkSelfPermission(p) == PERMISSION_GRANTED
    fun scope() = when {
        Build.VERSION.SDK_INT < 33 -> if (has(READ_EXTERNAL_STORAGE)) "full" else "none"
        has(READ_MEDIA_IMAGES) -> "full"
        Build.VERSION.SDK_INT >= 34 && has(READ_MEDIA_VISUAL_USER_SELECTED) -> "partial"
        else -> "none"
    }

    private val cols = arrayOf(M._ID, M.DISPLAY_NAME, M.RELATIVE_PATH, M.MIME_TYPE, M.SIZE, M.WIDTH, M.HEIGHT, M.DATE_TAKEN, M.DATE_MODIFIED)

    /** _ID 기준으로 이어 읽어 페이지 사이에 목록이 바뀌어도 빠뜨리지 않는다. */
    private fun pages(vol: String, cols: Array<String>, extra: String?, page: Int, f: (Cursor) -> Unit) {
        val uri = MediaStore.Images.Media.getContentUri(vol)
        var last = -1L
        while (true) {
            val q = Bundle().apply {
                putString(ContentResolver.QUERY_ARG_SQL_SELECTION, "${M._ID}>$last" + (extra?.let { " AND $it" } ?: ""))
                putString(ContentResolver.QUERY_ARG_SQL_SORT_ORDER, "${M._ID} ASC")
                putInt(ContentResolver.QUERY_ARG_LIMIT, page)
            }
            var n = 0
            ctx.contentResolver.query(uri, cols, q, null)?.use { c -> while (c.moveToNext()) { last = c.getLong(0); n++; f(c) } }
                ?: throw IllegalStateException("MediaStore 조회 실패")
            if (n < page) return
        }
    }

    fun run(): Map<String, Any> {
        val t0 = System.nanoTime(); val scope = scope(); val out = HashMap<String, Any>(); out["scope"] = scope
        val vols = if (scope == "none") emptySet() else MediaStore.getExternalVolumeNames(ctx)
        var added = 0; var changed = 0; var same = 0; var gone = 0; var relinked = 0; var full = false
        for (vol in vols) {
            // 조회 전에 기준점을 잡아야 조회 중에 생긴 변경을 다음 번에 다시 본다.
            val version = MediaStore.getVersion(ctx, vol); val gen = MediaStore.getGeneration(ctx, vol)
            var pv: String? = null; var pg = 0L; var ps: String? = null
            s.db.rawQuery("SELECT version,gen,scope FROM sync WHERE vol=?", arrayOf(vol)).use { if (it.moveToFirst()) { pv = it.getString(0); pg = it.getLong(1); ps = it.getString(2) } }
            val all = pv != version || ps != scope; full = full || all
            val rebuilt = pv != null && pv != version
            s.tx {
                if (rebuilt) { // ID가 바뀌었을 수 있다. 모두 옮겨 두고 지문으로 다시 잇는다.
                    s.db.execSQL("DROP TABLE IF EXISTS temp.old"); s.db.execSQL("CREATE TEMP TABLE old AS SELECT * FROM asset WHERE vol=?", arrayOf(vol))
                    s.db.execSQL("CREATE INDEX temp.oldfp ON old(name,path,size)"); s.db.execSQL("DELETE FROM asset WHERE vol=?", arrayOf(vol))
                }
                val sel = s.db.compileStatement("SELECT CASE WHEN size=? AND w=? AND h=? AND mtime=? THEN 1 ELSE 0 END FROM asset WHERE vol=? AND id=?")
                val ins = s.db.compileStatement("INSERT INTO asset(vol,id,name,path,mime,size,w,h,taken,mtime) VALUES(?,?,?,?,?,?,?,?,?,?)")
                val touch = s.db.compileStatement("UPDATE asset SET vis=0,name=?,path=?,taken=CASE WHEN ?3=0 THEN taken ELSE ?3 END WHERE vol=?4 AND id=?5")
                val reset = s.db.compileStatement("UPDATE asset SET vis=0,st=0,name=?,path=?,mime=?,size=?,w=?,h=?,taken=?,mtime=?,hash=NULL,lat=NULL,lon=NULL,off=NULL,err=NULL,loc=0,exifdate=0 WHERE vol=? AND id=?")
                val link = s.db.compileStatement("""UPDATE asset SET (st,ver,runs,hash,lat,lon,off,loc,exifdate,taken)=(SELECT st,ver,runs,hash,lat,lon,off,loc,exifdate,taken FROM temp.old o WHERE o.name=asset.name AND o.path=asset.path AND o.size=asset.size AND o.mtime=asset.mtime)
                    WHERE vol=? AND id=? AND 1=(SELECT COUNT(*) FROM temp.old o WHERE o.name=asset.name AND o.path=asset.path AND o.size=asset.size AND o.mtime=asset.mtime)""".takeIf { rebuilt } ?: "SELECT 1")
                fun str(st: android.database.sqlite.SQLiteStatement, i: Int, v: String?) = if (v == null) st.bindNull(i) else st.bindString(i, v)
                pages(vol, cols, if (all) null else "${M.GENERATION_MODIFIED}>$pg", 2000) { c ->
                    val id = c.getLong(0); val taken = if (c.isNull(7)) 0L else c.getLong(7)
                    sel.clearBindings(); for (i in 1..3) sel.bindLong(i, c.getLong(3 + i)); sel.bindLong(4, c.getLong(8)); sel.bindString(5, vol); sel.bindLong(6, id)
                    val hit = try { sel.simpleQueryForLong() } catch (_: android.database.sqlite.SQLiteDoneException) { -1L }
                    when (hit) {
                        -1L -> { ins.clearBindings(); ins.bindString(1, vol); ins.bindLong(2, id); str(ins, 3, c.getString(1)); str(ins, 4, c.getString(2)); str(ins, 5, c.getString(3))
                            for (i in 6..8) ins.bindLong(i, c.getLong(i - 2)); ins.bindLong(9, taken); ins.bindLong(10, c.getLong(8)); ins.executeInsert(); added++
                            if (rebuilt) { link.bindString(1, vol); link.bindLong(2, id); relinked += link.executeUpdateDelete() } }
                        1L -> { str(touch, 1, c.getString(1)); str(touch, 2, c.getString(2)); touch.bindLong(3, taken); touch.bindString(4, vol); touch.bindLong(5, id); touch.executeUpdateDelete(); same++ }
                        else -> { reset.clearBindings(); str(reset, 1, c.getString(1)); str(reset, 2, c.getString(2)); str(reset, 3, c.getString(3))
                            for (i in 4..6) reset.bindLong(i, c.getLong(i)); reset.bindLong(7, taken); reset.bindLong(8, c.getLong(8)); reset.bindString(9, vol); reset.bindLong(10, id); reset.executeUpdateDelete(); changed++ }
                    }
                }
                // 삭제는 generation 조회에 나오지 않으므로 ID 전체를 대조한다.
                s.db.execSQL("CREATE TEMP TABLE IF NOT EXISTS seen(id INTEGER PRIMARY KEY)"); s.db.execSQL("DELETE FROM temp.seen")
                val sn = s.db.compileStatement("INSERT OR IGNORE INTO temp.seen VALUES(?)")
                pages(vol, arrayOf(M._ID), null, 5000) { sn.bindLong(1, it.getLong(0)); sn.executeInsert() }
                // 일부 접근에서는 삭제와 선택 해제를 구분할 수 없다. 결과를 지우지 않고 숨긴다.
                val vis = if (scope == "full") 2 else 1
                gone += s.db.compileStatement("UPDATE asset SET vis=$vis WHERE vol='$vol' AND vis!=$vis AND vis!=2 AND id NOT IN (SELECT id FROM temp.seen)").executeUpdateDelete()
                s.db.compileStatement("UPDATE asset SET vis=0 WHERE vol='$vol' AND vis!=0 AND id IN (SELECT id FROM temp.seen)").executeUpdateDelete()
                s.db.execSQL("INSERT OR REPLACE INTO sync VALUES(?,?,?,?)", arrayOf(vol, version, gen, scope))
            }
        }
        // 위치 권한 없이 분석한 사진은 권한이 생기면 다시 읽는다. (제품에서는 EXIF만 다시 읽어 비용을 줄인다)
        val reread = if (scope != "none" && has(ACCESS_MEDIA_LOCATION)) s.db.compileStatement("UPDATE asset SET st=0 WHERE vis=0 AND st=1 AND loc=0").executeUpdateDelete() else 0
        // 분리된 볼륨과 권한 없음: 결과를 보존한다.
        val known = ArrayList<String>(); s.db.rawQuery("SELECT vol FROM sync", null).use { while (it.moveToNext()) known.add(it.getString(0)) }
        for (v in known - vols) { s.db.execSQL("UPDATE asset SET vis=? WHERE vol=? AND vis=0", arrayOf<Any>(if (scope == "none") 1 else 3, v)); s.db.execSQL("UPDATE sync SET scope='none' WHERE vol=?", arrayOf(v)) }
        out += mapOf("ms" to (System.nanoTime() - t0) / 1_000_000, "full" to full, "added" to added, "changed" to changed, "same" to same, "gone" to gone, "relinked" to relinked, "reread" to reread)
        return out
    }
}
