import SwiftUI

struct ChatView: View {
    @EnvironmentObject var store: ChatStore
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        if store.messages.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "p.circle.fill")
                                    .font(.system(size: 46))
                                    .foregroundStyle(Theme.accent)
                                Text("Peter GPT sẵn sàng")
                                    .font(.headline)
                                    .foregroundStyle(Theme.text)
                                Text("Hỏi gì cũng được.")
                                    .font(.caption)
                                    .foregroundStyle(Theme.muted)
                                Text("Made by Hoang Huy")
                                    .font(.caption2)
                                    .foregroundStyle(Theme.accentSoft)
                                    .padding(.top, 12)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 80)
                        }

                        ForEach(store.messages) { m in
                            Bubble(message: m).id(m.id)
                        }
                        if store.loading {
                            HStack {
                                ProgressView()
                                Text("Peter đang nghĩ…")
                                    .font(.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding()
                }
                .onChange(of: store.messages.count) { _ in
                    if let last = store.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Nhắn cho Peter…", text: $draft, axis: .vertical)
                    .lineLimit(1...5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .foregroundStyle(.white)

                Button {
                    let text = draft
                    draft = ""
                    Task { await store.send(text) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(draft.trimmingCharacters(in
