import SwiftUI
import CoreData

struct BookmarkFormView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: BookmarkFormViewModel
    @FocusState private var focusedField: FormField?
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage

    var onSave: (() -> Void)?

    init(editing entity: BookmarkEntity? = nil, onSave: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: BookmarkFormViewModel(editing: entity))
        self.onSave = onSave
    }

    enum FormField { case url, title, notes, tagInput }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.paleBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AppTheme.Spacing.md) {
                        urlCard
                        titleCard
                        tagsCard
                        notesCard
                        PrivacyInfoCard()
                        Spacer().frame(height: AppTheme.Spacing.xl)
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.top, AppTheme.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle(viewModel.editingEntity == nil ? AppStrings.newBookmark : AppStrings.editBookmark)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.cancel) { dismiss() }
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isSaving {
                        ProgressView().controlSize(.small)
                    } else {
                        Button(AppStrings.save) { save() }
                            .fontWeight(.semibold)
                            .foregroundColor(
                                viewModel.isFormValid
                                    ? AppTheme.Colors.primaryBlue
                                    : AppTheme.Colors.textSecondary
                            )
                            .disabled(!viewModel.isFormValid)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(AppStrings.done) { focusedField = nil }
                        .foregroundColor(AppTheme.Colors.primaryBlue)
                }
            }
            .alert(AppStrings.errorTitle, isPresented: .init(
                get: { viewModel.saveError != nil },
                set: { if !$0 { viewModel.saveError = nil } }
            )) {
                Button(AppStrings.ok) { viewModel.saveError = nil }
            } message: {
                Text(viewModel.saveError ?? "")
            }
            .onAppear {
                viewModel.validateURL(in: viewContext)
                if viewModel.editingEntity == nil {
                    focusedField = .url
                }
            }
        }
    }

    private var urlCard: some View {
        FormCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionLabel(text: AppStrings.websiteURL, icon: "link")

                HStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "link")
                        .foregroundColor(AppTheme.Colors.primaryBlue)
                        .frame(width: 20)

                    TextField("https://example.com", text: $viewModel.url)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .url)
                        .onChange(of: viewModel.url) { _, _ in
                            viewModel.validateURL(in: viewContext)
                            Task { await viewModel.fetchPageTitle() }
                        }
                        .submitLabel(.next)
                        .onSubmit { focusedField = .title }

                    if !viewModel.url.isEmpty {
                        Button {
                            viewModel.url = ""
                            viewModel.validateURL(in: viewContext)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(AppTheme.Colors.textSecondary)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button(AppStrings.paste) {
                            viewModel.pasteFromClipboard(in: viewContext)
                        }
                        .font(AppTheme.Typography.footnote(weight: .semibold))
                        .foregroundColor(AppTheme.Colors.primaryBlue)
                    }
                }
                .appInputStyle()

                if let error = viewModel.urlError {
                    statusLine(icon: "exclamationmark.circle.fill", text: error, color: AppTheme.Colors.errorRed)
                } else if let paste = viewModel.pasteMessage {
                    statusLine(icon: "exclamationmark.circle.fill", text: paste, color: AppTheme.Colors.errorRed)
                } else if viewModel.showsValidURLHint {
                    statusLine(icon: "checkmark.circle.fill", text: AppStrings.urlLooksGood, color: AppTheme.Colors.successGreen)
                }
            }
        }
    }

    private var titleCard: some View {
        FormCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionLabel(text: AppStrings.title, icon: "textformat")

                HStack(spacing: AppTheme.Spacing.sm) {
                    if viewModel.isFetchingTitle {
                        ProgressView()
                            .controlSize(.small)
                            .frame(width: 20)
                    } else {
                        Image(systemName: "character.cursor.ibeam")
                            .foregroundColor(AppTheme.Colors.primaryBlue)
                            .frame(width: 20)
                    }

                    TextField(viewModel.titlePlaceholder, text: $viewModel.title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .notes }
                }
                .appInputStyle()

                Text(AppStrings.leaveBlankForAutoFill)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
    }

    private var tagsCard: some View {
        FormCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionLabel(text: AppStrings.tagsLabel, icon: "tag.fill")

                if !viewModel.tags.isEmpty {
                    FlowLayout(spacing: AppTheme.Spacing.sm) {
                        ForEach(viewModel.tags, id: \.self) { tag in
                            TagChip(tag: tag) { viewModel.removeTag(tag) }
                        }
                    }
                }

                if !viewModel.isTagLimitReached {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "tag")
                            .foregroundColor(AppTheme.Colors.primaryBlue)
                            .frame(width: 20)

                        TextField(AppStrings.addTags, text: $viewModel.tagInput)
                            .focused($focusedField, equals: .tagInput)
                            .submitLabel(.done)
                            .onSubmit { viewModel.addTag() }

                        if !viewModel.tagInput.isEmpty {
                            Button(AppStrings.add) { viewModel.addTag() }
                                .font(AppTheme.Typography.footnote(weight: .semibold))
                                .foregroundColor(AppTheme.Colors.primaryBlue)
                        }
                    }
                    .appInputStyle()

                    Text(AppStrings.pressReturnToSaveTag)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                } else {
                    statusLine(icon: "exclamationmark.circle.fill", text: AppStrings.tagLimitReached, color: AppTheme.Colors.textSecondary)
                }
            }
        }
    }

    private var notesCard: some View {
        FormCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionLabel(text: AppStrings.notes, icon: "note.text")

                HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "text.alignleft")
                        .foregroundColor(AppTheme.Colors.primaryBlue)
                        .frame(width: 20)
                        .padding(.top, 2)

                    TextField(AppStrings.notesPlaceholder, text: $viewModel.description, axis: .vertical)
                        .focused($focusedField, equals: .notes)
                        .lineLimit(3...7)
                }
                .appInputStyle()

                HStack {
                    Text(AppStrings.visibleWithoutOpening)
                    Spacer()
                    Text("\(viewModel.descriptionRemaining)")
                        .foregroundColor(viewModel.descriptionRemaining < 50
                            ? AppTheme.Colors.errorRed
                            : AppTheme.Colors.textSecondary)
                }
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
    }

    private func statusLine(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
        .font(AppTheme.Typography.caption())
        .foregroundColor(color)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private func save() {
        viewModel.validateURL(in: viewContext)
        guard viewModel.isFormValid else {
            Haptics.warning()
            return
        }
        Task {
            do {
                try await viewModel.save(in: viewContext)
                Haptics.success()
                onSave?()
                dismiss()
            } catch {
                Haptics.error()
                viewModel.saveError = error.localizedDescription
            }
        }
    }
}

#Preview {
    BookmarkFormView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
