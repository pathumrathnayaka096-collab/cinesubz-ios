import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {

    var webView: WKWebView!
    var refreshControl: UIRefreshControl!
    let targetURL = "https://cinesubz.lk/"

    // Ad & Tracker Block Rules (JSON)
    let adBlockRulesJSON = """
    [
        {
            "trigger": {
                "url-filter": ".*",
                "if-domain": [
                    "*doubleclick.net*",
                    "*googlesyndication.com*",
                    "*googleadservices.com*",
                    "*adservice.google.*",
                    "*propellerads.com*",
                    "*popads.net*",
                    "*popcash.net*",
                    "*adsterra.com*",
                    "*revcontent.com*",
                    "*mgid.com*",
                    "*taboola.com*",
                    "*outbrain.com*",
                    "*exoclick.com*",
                    "*juicyads.com*",
                    "*trafficjunky.com*",
                    "*histats.com*",
                    "*googletagmanager.com*",
                    "*google-analytics.com*"
                ]
            },
            "action": {
                "type": "block"
            }
        }
    ]
    """

    override func loadView() {
        let webConfiguration = WKWebViewConfiguration()
        
        // Video Inline & Fullscreen Playback
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaTypesRequiringUserActionForPlayback = []
        
        webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Pull-to-Refresh
        refreshControl = UIRefreshControl()
        refreshControl.tintColor = .white
        refreshControl.addTarget(self, action: #selector(refreshWebView(_:)), for: .valueChanged)
        webView.scrollView.addSubview(refreshControl)
        
        // Ad-blocker rules compile කරලා WebView එකට add කිරීම
        applyAdBlockerAndLoad()
    }

    private func applyAdBlockerAndLoad() {
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "CinesubzAdBlockRules",
            encodedContentRuleList: adBlockRulesJSON
        ) { [weak self] ruleList, error in
            guard let self = self else { return }
            
            if let ruleList = ruleList {
                self.webView.configuration.userContentController.add(ruleList)
            }
            
            // Rules apply වුණත් නැතත් website එක load කිරීම
            DispatchQueue.main.async {
                if let url = URL(string: self.targetURL) {
                    self.webView.load(URLRequest(url: url))
                }
            }
        }
    }

    @objc func refreshWebView(_ sender: UIRefreshControl) {
        webView.reload()
        sender.endRefreshing()
    }

    // New window / popup requests block කිරීම හෝ same view එකේ load කිරීම
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        // External/popup new window එකක් නම් block කරන්න (අවශ්‍ය නම් load කරන්න)
        if navigationAction.targetFrame == nil {
            return nil
        }
        return nil
    }
}