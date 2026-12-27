import UIKit
import WebKit

class Ana: UIViewController, WKNavigationDelegate {
    let web = WKWebView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        web.frame = view.bounds
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.navigationDelegate = self
        view.addSubview(web)
        // iki parmakla basılı tut: adresi değiştir
        let jest = UILongPressGestureRecognizer(target: self, action: #selector(uzun))
        jest.numberOfTouchesRequired = 2
        view.addGestureRecognizer(jest)
        UIApplication.shared.isIdleTimerDisabled = true
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if web.url == nil {
            if let a = UserDefaults.standard.string(forKey: "adres"), let u = URL(string: a) {
                web.load(URLRequest(url: u))
            } else { sor("TıkPad bağlantısı") }
        }
    }

    @objc func uzun(_ g: UIGestureRecognizer) {
        if g.state == .began { sor("Bağlantıyı değiştir") }
    }

    func sor(_ baslik: String) {
        if presentedViewController != nil { return }
        let p = UIAlertController(title: baslik, message: "Sarı şeritteki IP ve PIN", preferredStyle: .alert)
        p.addTextField { $0.placeholder = "IP"; $0.keyboardType = .decimalPad }
        p.addTextField { $0.placeholder = "PIN"; $0.autocapitalizationType = .none; $0.autocorrectionType = .no }
        p.addAction(UIAlertAction(title: "Bağlan", style: .default) { _ in
            let ip = (p.textFields![0].text ?? "").replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
            let pin = (p.textFields![1].text ?? "").trimmingCharacters(in: .whitespaces).lowercased()
            let a = "http://\(ip):8765/?pin=\(pin)"
            if let u = URL(string: a) {
                UserDefaults.standard.set(a, forKey: "adres")
                self.web.load(URLRequest(url: u))
            } else { self.sor("Adres hatalı") }
        })
        present(p, animated: true)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        sor("Bağlanılamadı")
    }
}

class Uygulama: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = Ana()
        window?.makeKeyAndVisible()
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Uygulama.self))
