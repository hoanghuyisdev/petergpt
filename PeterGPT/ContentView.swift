import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ChatStore
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ChatView()
                .background(Theme.bg.ignoresSafeArea())
                .navigationTitle("Peter GPT")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Xoá") { store.reset() }
                            .tint(Theme.accent)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .tint(Theme.accent)
                    }
                }
                .sheet(isPresented: $showSettings) {
                    SettingsView()
                        .environmentObject(store)
                }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: ChatStore
    @Environment(\.dismiss) var dismiss
    @State private var key = ""
    @State private var base = ""
    @State private var model = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("API") {
                    SecureField("API Key", text: $key)
                    TextField("Base URL", text: $base)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Model", text: $model)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Text("Endpoint OpenAI-compatible: api.openai.com, api.groq.com/openai, openrouter.ai/api, hoặc proxy của mày.")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
                Section {
                    HStack {
                        Spacer()
                        Text("Peter GPT · Made by Hoang Huy")
                            .font(.caption2)
                            .foregroundStyle(Theme.muted)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Cài đặt")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        store.apiKey = key
                        store.baseURL = base
                        store.model = model
                        dismiss()
                    }
                }
            }
            .onAppear {
                key = store.apiKey
                base = store.baseURL
                model = store.model
            }
        }
    }
}
