import Foundation
import Combine

@MainActor
final class ChatStore: ObservableObject {
    @Published var messages: [Message] = []
    @Published var loading = false
    @Published var error: String?

    var baseURL: String {
        get { UserDefaults.standard.string(forKey: "peter.base") ?? "https://api.openai.com" }
        set { UserDefaults.standard.set(newValue, forKey: "peter.base") }
    }
    var model: String {
        get { UserDefaults.standard.string(forKey: "peter.model") ?? "gpt-4o-mini" }
        set { UserDefaults.standard.set(newValue, forKey: "peter.model") }
    }
    var apiKey: String {
        get { KeychainStore.read("peter.key") ?? "" }
        set { KeychainStore.save(newValue, forKey: "peter.key") }
    }

    func send(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !loading else { return }
        error = nil

        messages.append(Message(role: "user", content: trimmed))
        loading = true

        let ctx = [Message(role: "system", content: "Bạn là Peter GPT, trợ lý ngắn gọn, thẳng, vui tính.")] + messages
        do {
            guard !apiKey.isEmpty else {
                throw NSError(domain: "PeterGPT", code: 401,
                              userInfo: [NSLocalizedDescriptionKey: "Chưa có API key"])
            }
            let svc = ChatService(baseURL: URL(string: baseURL)!, apiKey: apiKey)
            let reply = try await svc.send(messages: ctx, model: model)
            messages.append(Message(role: "assistant", content: reply))
        } catch {
            self.error = error.localizedDescription
            messages.append(Message(role: "assistant", content: "Lỗi: \(error.localizedDescription)"))
        }
        loading = false
    }

    func reset() {
        messages.removeAll()
    }
}
