import CryptoKit
import ImageIO
import Photos
import UIKit

/// PhotoKit 읽기 전용. 쓰기와 삭제는 하지 않는다. iCloud에서는 사용자가 공유를 누른 사진만 내려받는다.
/// 쪽을 이어 읽는 동안의 목록만 잠깐 들고 있다. DB도 다른 상태도 갖지 않는다.
/// entries와 ids는 한 줄(serial)에서만 부른다.
final class PhotoReader {
  static let volume = "library"
  private var listing: PHFetchResult<PHAsset>?
  private var idListing: PHFetchResult<PHAsset>?

  func access() -> [String: Any] {
    let scope: String
    switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
    case .authorized: scope = "full"
    case .limited: scope = "partial"
    default: scope = "none"
    }
    return ["scope": scope, "location": true]
  }

  /// 기록은 기기 백업과 iCloud 백업에서 뺀다.
  func dataDirectory() throws -> String {
    var url = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appendingPathComponent("album", isDirectory: true)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try url.setResourceValues(values)
    return url.path
  }

  func overheated() -> Bool {
    let s = ProcessInfo.processInfo.thermalState
    return s == .serious || s == .critical
  }

  /// iOS의 변경 기준점은 숫자가 아니고, 새로 들어온 옛 사진을 날짜로 가려낼 수도 없다. 그래서 늘 전체 목록을 읽는다.
  func volumes() -> [[String: Any]] { [["name": Self.volume, "version": "1", "generation": 0]] }

  private func fetch() -> PHFetchResult<PHAsset> {
    let o = PHFetchOptions()
    o.includeAssetSourceTypes = [.typeUserLibrary, .typeiTunesSynced]
    return PHAsset.fetchAssets(with: .image, options: o)
  }

  func entries(cursor: String?, limit: Int) -> [String: Any?] {
    if cursor == nil || listing == nil { listing = fetch() }
    guard let all = listing else { return ["items": [Any](), "next": nil] }
    let from = Int(cursor ?? "0") ?? 0, to = min(from + limit, all.count)
    var items = [[String: Any?]]()
    items.reserveCapacity(max(0, to - from))
    for i in from..<max(from, to) {
      let a = all.object(at: i)
      // 파일 이름과 크기는 사진마다 따로 물어야 해서 느리다. 목록에서는 비워 두고, 크기 0은 "모름"이다.
      items.append([
        "id": a.localIdentifier, "name": "", "path": a.mediaSubtypes.contains(.photoScreenshot) ? "Screenshots/" : "", "mime": "",
        "size": 0, "width": a.pixelWidth, "height": a.pixelHeight,
        "takenAt": a.creationDate.map { Int($0.timeIntervalSince1970 * 1000) },
        "modifiedAt": Int((a.modificationDate ?? a.creationDate ?? Date(timeIntervalSince1970: 0)).timeIntervalSince1970),
      ])
    }
    if to >= all.count { listing = nil }
    return ["items": items, "next": to < all.count ? String(to) : nil]
  }

  func ids(cursor: String?, limit: Int) -> [String: Any?] {
    if cursor == nil || idListing == nil { idListing = fetch() }
    guard let all = idListing else { return ["items": [Any](), "next": nil] }
    let from = Int(cursor ?? "0") ?? 0, to = min(from + limit, all.count)
    var items = [String]()
    for i in from..<max(from, to) { items.append(all.object(at: i).localIdentifier) }
    if to >= all.count { idListing = nil }
    return ["items": items, "next": to < all.count ? String(to) : nil]
  }

  private func find(_ ids: [String]) -> [String: PHAsset] {
    var out = [String: PHAsset]()
    PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil).enumerateObjects { a, _, _ in out[a.localIdentifier] = a }
    return out
  }

  /// 순서를 지키며 나눠서 처리한다.
  private func each<T>(_ ids: [String], _ work: @escaping (PHAsset?) -> T) -> [T] {
    let found = find(ids), lock = NSLock()
    var out = [T?](repeating: nil, count: ids.count)
    // 한꺼번에 많이 열면 메모리가 튄다. 세 장씩만 연다.
    let gate = OperationQueue()
    gate.maxConcurrentOperationCount = 3
    gate.qualityOfService = .utility
    for (i, id) in ids.enumerated() {
      gate.addOperation {
        autoreleasepool {
          let r = work(found[id])
          lock.lock()
          out[i] = r
          lock.unlock()
        }
      }
    }
    gate.waitUntilAllOperationsAreFinished()
    return out.map { $0! }
  }

  func meta(_ ids: [String]) -> [[String: Any?]] {
    each(ids) { a in
      guard let a = a else { return ["error": "missing"] }
      let at = a.location?.coordinate
      // 촬영본인지 짐작할 때 쓴다. 위치가 있는 사진은 필요 없다.
      let type = at == nil ? PHAssetResource.assetResources(for: a).first(where: { $0.type == .photo })?.uniformTypeIdentifier : nil
      return [
        "latitude": at?.latitude, "longitude": at?.longitude, "takenAt": a.creationDate.map { Int($0.timeIntervalSince1970 * 1000) },
        "offsetMinutes": self.offset(a), "locationRead": true, "mime": type.map(Self.mime),
      ]
    }
  }

  private static func mime(_ type: String) -> String {
    switch type {
    case "public.heic", "public.heif": return "image/heic"
    case "public.jpeg": return "image/jpeg"
    case "public.png": return "image/png"
    case "com.adobe.raw-image": return "image/x-adobe-dng"
    default: return type
    }
  }

  /// PhotoKit은 찍은 곳의 시차를 알려 주지 않는다. 지금 기기의 시간대와 멀리 떨어진 곳에서 찍은 사진만 파일에서 읽는다.
  /// 파일이 기기에 없거나 시차가 적혀 있지 않으면 경도로 어림한다. nil이면 기기의 시간대로 본다.
  private func offset(_ a: PHAsset) -> Int? {
    guard let lon = a.location?.coordinate.longitude, let taken = a.creationDate else { return nil }
    let solar = lon / 15, here = Double(TimeZone.current.secondsFromGMT(for: taken)) / 3600
    if abs(solar - here) <= 0.75 { return nil }
    return exifOffset(a) ?? Int(solar.rounded()) * 60
  }

  private func exifOffset(_ a: PHAsset) -> Int? {
    let o = PHImageRequestOptions()
    o.isSynchronous = true
    o.isNetworkAccessAllowed = false
    o.version = .original
    var minutes: Int?
    PHImageManager.default().requestImageDataAndOrientation(for: a, options: o) { data, _, _, _ in
      guard let data = data, let source = CGImageSourceCreateWithData(data as CFData, nil),
        let all = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
        let exif = all[kCGImagePropertyExifDictionary] as? [CFString: Any],
        let s = exif[kCGImagePropertyExifOffsetTimeOriginal] as? String
      else { return }
      minutes = Self.minutes(s)
    }
    return minutes
  }

  /// "+09:00" → 540
  static func minutes(_ s: String) -> Int? {
    let t = s.trimmingCharacters(in: .whitespaces), parts = t.dropFirst().split(separator: ":")
    guard let sign = t.first, sign == "+" || sign == "-", parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return nil }
    return (h * 60 + m) * (sign == "-" ? -1 : 1)
  }

  /// 기기에 있는 것 중 가장 좋은 그림. iCloud에만 있으면 [cloud]일 때만 받아 오고, 아니면 남아 있는 작은 그림을 쓴다.
  private func image(_ a: PHAsset, _ size: Int, cloud: Bool = false) -> UIImage? {
    for mode in [PHImageRequestOptionsDeliveryMode.highQualityFormat, .fastFormat] {
      let o = PHImageRequestOptions()
      o.isSynchronous = true
      o.isNetworkAccessAllowed = cloud && mode == .highQualityFormat
      o.resizeMode = .fast
      o.deliveryMode = mode
      var out: UIImage?
      PHImageManager.default().requestImage(for: a, targetSize: CGSize(width: size, height: size), contentMode: .aspectFit, options: o) { image, _ in
        if let image = image { out = image }
      }
      if out != nil { return out }
    }
    return nil
  }

  func thumbnail(_ id: String, _ size: Int, cloud: Bool) -> Data? {
    autoreleasepool {
      guard let a = find([id])[id] else { return nil }
      return image(a, size, cloud: cloud)?.jpegData(compressionQuality: 0.85)
    }
  }

  func prints(_ ids: [String]) -> [[String: Any?]] {
    each(ids) { a in
      guard let a = a else { return ["error": "missing"] }
      guard let image = self.image(a, 512) else { return ["error": "cloudOnly"] }
      return Self.fingerprint(image) ?? ["error": "tooSmall"]
    }
  }

  /// 작은 사진을 64×64 밝기로 줄이고 또렷함을 잰다. 계산은 PhotoReader.kt의 fingerprint와 같다.
  private static func fingerprint(_ image: UIImage) -> [String: Any?]? {
    let long = max(image.size.width, image.size.height) * image.scale
    guard long > 0 else { return nil }
    let k = min(1, 512 / long) * image.scale
    let w = Int((image.size.width * k).rounded()), h = Int((image.size.height * k).rounded())
    guard w >= 64, h >= 64 else { return nil }
    var rgba = [UInt8](repeating: 0, count: w * h * 4)
    let drawn: Bool = rgba.withUnsafeMutableBytes { raw in
      guard let c = CGContext(data: raw.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
      // UIImage.draw는 회전 표시까지 반영한다. 위가 0이 되도록 축을 뒤집는다.
      c.translateBy(x: 0, y: CGFloat(h))
      c.scaleBy(x: 1, y: -1)
      UIGraphicsPushContext(c)
      image.draw(in: CGRect(x: 0, y: 0, width: w, height: h))
      UIGraphicsPopContext()
      return true
    }
    guard drawn else { return nil }
    var px = [Int](repeating: 0, count: w * h)
    for i in 0..<(w * h) { px[i] = (Int(rgba[i * 4]) * 299 + Int(rgba[i * 4 + 1]) * 587 + Int(rgba[i * 4 + 2]) * 114) / 1000 }
    var luma = [UInt8](repeating: 0, count: 64 * 64)
    for y in 0..<64 {
      let y0 = y * h / 64, y1 = max(y0 + 1, (y + 1) * h / 64)
      for x in 0..<64 {
        let x0 = x * w / 64, x1 = max(x0 + 1, (x + 1) * w / 64)
        var s = 0
        for j in y0..<y1 { for i in x0..<x1 { s += px[j * w + i] } }
        luma[y * 64 + x] = UInt8(s / ((y1 - y0) * (x1 - x0)))
      }
    }
    var sum = 0.0
    for y in 1..<(h - 1) {
      for x in 1..<(w - 1) {
        let i = y * w + x, d = 4 * px[i] - px[i - 1] - px[i + 1] - px[i - w] - px[i + w]
        sum += Double(d * d)
      }
    }
    return ["luma": Data(luma), "sharpness": sum / Double((w - 2) * (h - 2))]
  }

  private static let shared = FileManager.default.temporaryDirectory.appendingPathComponent("share", isDirectory: true)

  /// 공유 창에 넘길 원본을 임시 폴더에 꺼낸다. 편집한 사진은 편집한 결과를 꺼낸다. 다 쓰면 clearShared로 지운다.
  /// 원본이 iCloud에만 있으면 내려받는다. 못 꺼내면 까닭(missing, cloud)을 넘긴다.
  func export(_ id: String, _ done: @escaping (URL?, String?) -> Void) {
    guard let a = find([id])[id] else { return done(nil, "missing") }
    let all = PHAssetResource.assetResources(for: a), original = all.first(where: { $0.type == .photo })
    guard let r = all.first(where: { $0.type == .fullSizePhoto }) ?? original else { return done(nil, "missing") }
    clearShared()
    // 편집본의 이름은 모두 FullSizeRender라서 원래 이름에 확장자만 맞춘다.
    let name = ((original ?? r).originalFilename as NSString).lastPathComponent as NSString
    let url = Self.shared.appendingPathComponent("\(name.deletingPathExtension).\((r.originalFilename as NSString).pathExtension)")
    do { try FileManager.default.createDirectory(at: Self.shared, withIntermediateDirectories: true) } catch { return done(nil, "failed") }
    let o = PHAssetResourceRequestOptions()
    o.isNetworkAccessAllowed = true
    PHAssetResourceManager.default().writeData(for: r, toFile: url, options: o) { e in
      if e != nil { self.clearShared() }
      done(e == nil ? url : nil, e == nil ? nil : "cloud")
    }
  }

  func clearShared() { try? FileManager.default.removeItem(at: Self.shared) }

  func digests(_ ids: [String]) -> [String?] {
    each(ids) { a in a.flatMap(self.digest) }
  }

  private func digest(_ a: PHAsset) -> String? {
    let all = PHAssetResource.assetResources(for: a)
    // 편집한 사진은 보이는 결과끼리 견준다.
    guard let r = all.first(where: { $0.type == .fullSizePhoto }) ?? all.first(where: { $0.type == .photo }) else { return nil }
    let o = PHAssetResourceRequestOptions()
    o.isNetworkAccessAllowed = false
    let done = DispatchSemaphore(value: 0)
    var hash = SHA256(), failed = false
    PHAssetResourceManager.default().requestData(for: r, options: o, dataReceivedHandler: { hash.update(data: $0) }, completionHandler: { e in
      failed = e != nil
      done.signal()
    })
    done.wait()
    return failed ? nil : hash.finalize().map { String(format: "%02x", $0) }.joined()
  }
}
