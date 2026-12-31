import Flutter
import Photos
import PhotosUI
import UIKit

/// Dart의 PhotoLibrary와 PhotoReader를 잇는다. 사진 이름과 좌표를 로그에 남기지 않는다.
final class PhotoLibraryBridge: NSObject, FlutterStreamHandler, PHPhotoLibraryChangeObserver {
  private let reader = PhotoReader()
  private let query = DispatchQueue(label: "araseo.photos.query", qos: .utility)
  /// 화면에 보일 작은 사진은 분석과 다른 줄에서 만들어, 분석 중에도 스크롤이 밀리지 않게 한다.
  private let thumbs: OperationQueue = {
    let q = OperationQueue()
    q.maxConcurrentOperationCount = 3
    q.qualityOfService = .userInitiated
    return q
  }()
  /// iCloud에서 받아 오는 큰 그림은 몇 초씩 걸려 작은 사진 줄을 막지 않게 따로 둔다.
  private let downloads: OperationQueue = {
    let q = OperationQueue()
    q.maxConcurrentOperationCount = 2
    q.qualityOfService = .userInitiated
    return q
  }()
  private var sink: FlutterEventSink?
  private var observing = false

  init(messenger: FlutterBinaryMessenger) {
    super.init()
    FlutterMethodChannel(name: "araseo/photo_library", binaryMessenger: messenger).setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return result(FlutterError(code: "closed", message: nil, details: nil)) }
      self.handle(call, result)
    }
    FlutterEventChannel(name: "araseo/photo_library/changes", binaryMessenger: messenger).setStreamHandler(self)
  }

  deinit { if observing { PHPhotoLibrary.shared().unregisterChangeObserver(self) } }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:], cursor = args["cursor"] as? String, limit = args["limit"] as? Int ?? 1000, ids = args["ids"] as? [String] ?? []
    switch call.method {
    case "access": result(reader.access())
    case "requestAccess": requestAccess(result)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    case "dataDirectory":
      do { result(try reader.dataDirectory()) } catch { result(FlutterError(code: "failed", message: "dataDirectory", details: nil)) }
    case "overheated": result(reader.overheated())
    case "volumes": work(result) { $0.volumes() }
    case "entries": work(result) { Self.plain($0.entries(cursor: cursor, limit: limit)) }
    case "ids": work(result) { Self.plain($0.ids(cursor: cursor, limit: limit)) }
    case "readMeta": work(result) { $0.meta(ids).map(Self.plain) }
    case "prints": work(result) { $0.prints(ids).map(Self.plain) }
    case "digests": work(result) { $0.digests(ids).map { $0 as Any? ?? NSNull() } }
    case "thumbnail":
      guard let id = args["id"] as? String, let size = args["size"] as? Int else { return result(FlutterError(code: "failed", message: "arguments", details: nil)) }
      let cloud = args["cloud"] as? Bool ?? false
      (cloud ? downloads : thumbs).addOperation { [reader] in
        let data = reader.thumbnail(id, size, cloud: cloud)
        DispatchQueue.main.async {
          result(data.map { FlutterStandardTypedData(bytes: $0) as Any } ?? FlutterError(code: "failed", message: "thumbnail", details: nil))
        }
      }
    case "share":
      guard let id = args["id"] as? String else { return result(FlutterError(code: "failed", message: "arguments", details: nil)) }
      share(id, result)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func work(_ result: @escaping FlutterResult, _ f: @escaping (PhotoReader) -> Any) {
    query.async { [reader] in
      let r = autoreleasepool { f(reader) }
      DispatchQueue.main.async { result(r) }
    }
  }

  /// 채널은 nil이 든 Swift 값을 옮기지 못한다. nil은 NSNull로, Data는 바이트 묶음으로 바꾼다.
  private static func plain(_ m: [String: Any?]) -> [String: Any] {
    m.mapValues { v in
      guard let v = v else { return NSNull() }
      if let d = v as? Data { return FlutterStandardTypedData(bytes: d) }
      if let list = v as? [[String: Any?]] { return list.map(plain) }
      return v
    }
  }

  /// 처음이면 권한 창을, 고른 사진만 허용한 상태면 사진을 더 고르는 창을 연다. 거절한 뒤에는 iOS가 다시 묻지 않는다.
  private func requestAccess(_ result: @escaping FlutterResult) {
    let answer = { [weak self] in
      DispatchQueue.main.async {
        self?.observe()
        result(self?.reader.access())
      }
    }
    switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
    case .notDetermined: PHPhotoLibrary.requestAuthorization(for: .readWrite) { _ in answer() }
    case .limited:
      guard let top = Self.top() else { return answer() }
      PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: top) { _ in answer() }
    default: answer()
    }
  }

  /// iOS의 공유 창을 연다. 창이 뜨면 바로 답한다. 어디로 보낼지는 사용자가 고른다.
  private func share(_ id: String, _ result: @escaping FlutterResult) {
    query.async { [reader] in
      reader.export(id) { url, error in
        DispatchQueue.main.async {
          guard let url = url, let top = Self.top() else {
            reader.clearShared()
            return result(FlutterError(code: error ?? "failed", message: nil, details: nil))
          }
          let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
          // 이미 사진첩에 있는 사진이다. 다시 저장하면 사본이 생긴다.
          sheet.excludedActivityTypes = [.saveToCameraRoll]
          sheet.completionWithItemsHandler = { type, completed, _, _ in
            // 보낼 앱을 고르다 그만두면 창이 남아 있다. 창이 닫힐 때만 지운다.
            if completed || type == nil { reader.clearShared() }
          }
          // 아이패드에서는 기준 자리가 없으면 앱이 꺼진다.
          sheet.popoverPresentationController?.sourceView = top.view
          sheet.popoverPresentationController?.sourceRect = CGRect(x: top.view.bounds.maxX - 40, y: top.view.safeAreaInsets.top + 40, width: 1, height: 1)
          top.present(sheet, animated: true)
          result(nil)
        }
      }
    }
  }

  private static func top() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var c = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }?.rootViewController
    while let next = c?.presentedViewController { c = next }
    return c
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    observe()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  /// 권한을 받기 전에 등록하면 권한 창이 먼저 뜰 수 있어, 받은 뒤에 등록한다.
  private func observe() {
    let s = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    guard !observing, sink != nil, s == .authorized || s == .limited else { return }
    observing = true
    PHPhotoLibrary.shared().register(self)
  }

  func photoLibraryDidChange(_ changeInstance: PHChange) {
    DispatchQueue.main.async { [weak self] in self?.sink?(nil) }
  }
}
