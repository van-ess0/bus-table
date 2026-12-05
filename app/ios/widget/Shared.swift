import Foundation
import Security

// What the app shares with the widget through the Keychain, written by
// app/vault/ios.cpp: the saved stops (see core/store.js) and the city accounts.
struct SavedStop: Codable {
    let provider: String
    let id: String
    let name: String
    let lines: [String]
    let city: String

    var key: String { provider + "/" + id }
}

enum Shared {
    static func stops() -> [SavedStop] {
        guard let data = read("widget:stops") else { return [] }
        return (try? JSONDecoder().decode([SavedStop].self, from: data)) ?? []
    }

    // The account of a city, or an empty one.
    static func account(_ provider: String) -> Any {
        guard let data = read(provider),
              let account = try? JSONSerialization.jsonObject(with: data) else { return [String: String]() }
        return account
    }

    private static func read(_ name: String) -> Data? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "io.github.van-ess0.bustable",
            kSecAttrAccount: name,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var found: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &found) == errSecSuccess else { return nil }
        return found as? Data
    }
}
