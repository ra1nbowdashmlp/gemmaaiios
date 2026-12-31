
import AuthenticationServices
import CryptoKit

class MainVC: CAPBridgeViewController {
    override func capacitorDidLoad() { bridge?.registerPluginInstance(NativePlugin()) }
}

@objc(NativePlugin)
class NativePlugin: CAPPlugin, CAPBridgedPlugin, ASWebAuthenticationPresentationContextProviding {
    let identifier = "NativePlugin"
    let jsName = "Native"
    let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "setIcon", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "signIn", returnType: CAPPluginReturnPromise)
    ]
    var session: ASWebAuthenticationSession?

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return bridge!.viewController!.view.window!
    }

    @objc func setIcon(_ call: CAPPluginCall) {
        let name = call.getString("name") ?? ""
        DispatchQueue.main.async {
            UIApplication.shared.setAlternateIconName(name.isEmpty ? nil : name) { error in
                if let e = error { call.reject(e.localizedDescription) } else { call.resolve() }
            }
        }
    }

    @objc func signIn(_ call: CAPPluginCall) {
        guard let id = call.getString("clientId") else { return call.reject("Нет Client ID") }
        let scheme = id.split(separator: ".").reversed().joined(separator: ".")
        let redirect = scheme + ":/oauth"
        let verifier = UUID().uuidString + UUID().uuidString
        let challenge = Data(SHA256.hash(data: Data(verifier.utf8))).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        var url = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        url.queryItems = ["client_id": id, "redirect_uri": redirect, "response_type": "code",
            "scope": "openid email profile", "code_challenge": challenge,
            "code_challenge_method": "S256"].map { URLQueryItem(name: $0.key, value: $0.value) }
        DispatchQueue.main.async {
            self.session = ASWebAuthenticationSession(url: url.url!, callbackURLScheme: scheme) { back, _ in
                guard let back = back,
                      let code = URLComponents(url: back, resolvingAgainstBaseURL: false)?
                        .queryItems?.first(where: { $0.name == "code" })?.value
                else { return call.reject("Вход отменён") }
                var req = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
                req.httpMethod = "POST"
                req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                var body = URLComponents()
                body.queryItems = ["client_id": id, "code": code, "code_verifier": verifier,
                    "redirect_uri": redirect, "grant_type": "authorization_code"]
                    .map { URLQueryItem(name: $0.key, value: $0.value) }
                req.httpBody = body.percentEncodedQuery?.data(using: .utf8)
                URLSession.shared.dataTask(with: req) { data, _, _ in
                    guard let d = data,
                          let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                          let token = json["id_token"] as? String
                    else { return call.reject("Google не вернул токен") }
                    call.resolve(["idToken": token])
                }.resume()
            }
            self.session?.presentationContextProvider = self
            self.session?.start()
        }
    }
}
