import SwiftUI

struct LenguajeView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedLanguage: String = "Español"
    @State private var searchText: String = ""

    let languages = [
        Language(code: "es", name: "Español", flag: "🇪🇸"),
        Language(code: "en", name: "Ingles", flag: "🇬🇧")
    ]

    var filteredLanguages: [Language] {
        if searchText.isEmpty {
            return languages
        }
        return languages.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)

                TextField("Buscar idioma", text: $searchText)
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)

            // Language List
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(filteredLanguages) { language in
                        LanguageRow(
                            language: language,
                            isSelected: selectedLanguage == language.name,
                            onTap: {
                                selectedLanguage = language.name
                                // TODO: Save language preference
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }

            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Lenguaje")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            

            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // TODO: Handle additional settings
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundColor(.primary)
                }
            }
        }
    }
}

struct Language: Identifiable {
    let id = UUID()
    let code: String
    let name: String
    let flag: String
}

struct LanguageRow: View {
    let language: Language
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Flag
                Text(language.flag)
                    .font(.system(size: 24))

                // Language Name
                Text(language.name)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)

                Spacer()

                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.brandPrimary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.brandPrimary : Color(.systemGray5), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationStack {
        LenguajeView()
    }
}
