import SwiftUI
import AVFoundation
import WebKit

@main
struct SocksPlayerApp: App {
    var body: some Scene {
        WindowGroup {
            PlayerWebView()
                .ignoresSafeArea()
                .preferredColorScheme(.light)
        }
    }
}

struct PlayerWebView: UIViewRepresentable {

    func makeUIView(context: Context) -> WKWebView {
        // 直播时保持屏幕常亮，避免讲到一半自动锁屏
        UIApplication.shared.isIdleTimerDisabled = true

        // 音频会话按“媒体播放”处理：
        // 1) 手机静音键打开也能出声
        // 2) 切到后台 / 锁屏后可以继续播放、自动接下一句
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.isOpaque = false
        let bg = UIColor(red: 244.0 / 255.0, green: 245.0 / 255.0, blue: 247.0 / 255.0, alpha: 1)
        webView.backgroundColor = bg
        webView.scrollView.backgroundColor = bg

        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }

        if let url = Bundle.main.url(forResource: "player", withExtension: "html", subdirectory: "Web") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else if let url = Bundle.main.url(forResource: "player", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
