package dev.poc.photo_probe

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import java.io.File

/** 원본은 저장하지 않는다. ID, 지문, 분석 결과만 둔다. OS 백업 대상이 아닌 폴더를 쓴다. */
class Store(ctx: Context) {
    val file = File(ctx.noBackupFilesDir, "probe.db")
    val db: SQLiteDatabase = SQLiteDatabase.openOrCreateDatabase(file, null).apply {
        enableWriteAheadLogging()
        // vis: 0 보임, 1 권한 밖이라 안 보임, 2 삭제됨, 3 저장장치 분리됨 / st: 0 대기, 1 완료, 2 실패
        execSQL("""CREATE TABLE IF NOT EXISTS asset(vol TEXT NOT NULL, id INTEGER NOT NULL, name TEXT, path TEXT, mime TEXT,
            size INTEGER, w INTEGER, h INTEGER, taken INTEGER, vis INTEGER NOT NULL DEFAULT 0, st INTEGER NOT NULL DEFAULT 0, ver INTEGER NOT NULL DEFAULT 0,
            runs INTEGER NOT NULL DEFAULT 0, hash INTEGER, lat REAL, lon REAL, off TEXT, err TEXT, mtime INTEGER, loc INTEGER NOT NULL DEFAULT 0, exifdate INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(vol,id)) WITHOUT ROWID""")
        execSQL("CREATE INDEX IF NOT EXISTS todo ON asset(vis,st,taken DESC)")
        execSQL("CREATE TABLE IF NOT EXISTS sync(vol TEXT PRIMARY KEY, version TEXT, gen INTEGER, scope TEXT)")
    }
    inline fun <T> tx(f: () -> T): T {
        db.beginTransactionNonExclusive()
        try { val r = f(); db.setTransactionSuccessful(); return r } finally { db.endTransaction() }
    }
    fun one(sql: String, vararg a: String): Long = db.rawQuery(sql, a).use { if (it.moveToFirst()) it.getLong(0) else 0L }
    fun stats() = mapOf(
        "visible" to one("SELECT COUNT(*) FROM asset WHERE vis=0"), "done" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND st=1"),
        "pending" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND st=0"), "failed" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND st=2"),
        "hidden" to one("SELECT COUNT(*) FROM asset WHERE vis=1"), "deleted" to one("SELECT COUNT(*) FROM asset WHERE vis=2"),
        "gps" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND lat IS NOT NULL"), "noOffset" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND st=1 AND off IS NULL"),
        "noDate" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND taken=0"), "exifDate" to one("SELECT COUNT(*) FROM asset WHERE vis=0 AND exifdate=1"),
        "runs" to one("SELECT COALESCE(SUM(runs),0) FROM asset"), "dbBytes" to file.length())
}
