//
//  PremiumPaywallView.swift
//  lifelog
//
//  Created by Codex on 2026/02/06.
//

import SwiftUI
import StoreKit

struct PremiumPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var monetization = MonetizationService.shared
    @State private var isPurchasing = false
    @State private var showManageSubscriptions = false
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    featureList
                    if monetization.isJapanStorefront {
                        japanStorefrontNotice
                    } else {
                        subscriptionTerms
                        productsSection
                        restoreSection
                    }
                }
                .padding()
            }
            .navigationTitle("lifelify Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .task {
                await monetization.loadProductsIfNeeded(force: false)
            }
            .onChange(of: monetization.errorMessage) { _, newValue in
                if let newValue, newValue.isEmpty == false {
                    alertMessage = newValue
                }
            }
            .onChange(of: monetization.isPremiumUnlocked) { _, unlocked in
                if unlocked && !monetization.isJapanStorefront {
                    ToastManager.shared.show(emoji: "🎉", message: String(localized: "プレミアムが有効になりました"))
                    dismiss()
                }
            }
            .alert("お知らせ", isPresented: Binding(
                get: { alertMessage != nil },
                set: { if $0 == false { alertMessage = nil } }
            )) {
                Button("OK") { }
            } message: {
                Text(alertMessage ?? "")
            }
            .manageSubscriptionsSheet(isPresented: $showManageSubscriptions)
        }
    }

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 8) {
            premiumFeatureRow(String(localized: "習慣の草ヒートマップを解放"))
            premiumFeatureRow(String(localized: "振り返りカレンダーの地図表示を解放"))
            premiumFeatureRow(String(localized: "日記の場所保存を解放"))
            premiumFeatureRow(String(localized: "未来への手紙 / 大切な人への手紙を解放"))
            premiumFeatureRow(String(localized: "ロック画面カレンダーを解放"))
            premiumFeatureRow(String(localized: "ホーム画面 / ロック画面ウィジェットを解放"))
            premiumFeatureRow(String(localized: "習慣とカウントダウンの登録上限を解除"))
            premiumFeatureRow(String(localized: "アプリテーマ・アイコン変更を解放"))
            premiumFeatureRow(String(localized: "日記の動画添付を解放"))
        }
    }

    private func premiumFeatureRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(.green)
            Text(text)
                .font(.subheadline)
        }
    }

    private var japanStorefrontNotice: some View {
        PremiumLockCard(title: String(localized: "日本ストアは無料です"),
                        message: String(localized: "日本ストアでは全機能を無料で利用できます。"),
                        actionTitle: String(localized: "閉じる"),
                        action: { dismiss() })
    }

    @ViewBuilder
    private var productsSection: some View {
        if monetization.isPremiumUnlocked {
            VStack(alignment: .leading, spacing: 8) {
                Label("プレミアムが有効です", systemImage: "checkmark.seal.fill")
                Button("サブスクリプションを管理") {
                    showManageSubscriptions = true
                }
                .buttonStyle(.bordered)
            }
        } else if monetization.isLoadingProducts && monetization.availableProducts.isEmpty {
            HStack(spacing: 10) {
                ProgressView()
                Text("プラン情報を読み込み中...")
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)
        } else if monetization.availableProducts.isEmpty {
            PremiumLockCard(title: String(localized: "プラン情報を取得できませんでした"),
                            message: monetization.productLoadErrorMessage
                                ?? String(localized: "通信状況を確認して、しばらくしてから再試行してください。"),
                            actionTitle: String(localized: "再読み込み"),
                            action: { _Concurrency.Task { await monetization.loadProductsIfNeeded(force: true) } })
        } else {
            VStack(spacing: 10) {
                ForEach(monetization.availableProducts, id: \.id) { product in
                    Button {
                        purchase(product)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.displayName)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text(billingPeriod(for: product))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(product.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.leading)
                            }
                            Spacer()
                            Text(product.displayPrice)
                                .font(.headline)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .padding()
                        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(isPurchasing)
                }
            }
        }
    }

    private func billingPeriod(for product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else {
            return String(localized: "買い切り（1回のみ）")
        }
        switch period {
        case .monthly: return String(localized: "月額（1か月）")
        case .yearly: return String(localized: "年額（1年）")
        default: return period.formatted(product.subscriptionPeriodFormatStyle)
        }
    }

    private var subscriptionTerms: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("購入代金は購入確定時にApple Accountに請求されます。サブスクリプションは期間終了の24時間前までに解約しない限り自動更新され、更新料金は期間終了前の24時間以内に請求されます。購入後はApp Storeのアカウント設定で管理・解約できます。買い切りプランのお支払いは1回のみです。")
                .foregroundStyle(.secondary)
            Link("利用規約（Apple標準EULA）", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
            Link("プライバシーポリシー", destination: URL(string: "https://inazumimakoto.github.io/lifelog-support/")!)
        }
        .font(.footnote)
    }

    private var restoreSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: restorePurchases) {
                HStack {
                    if isPurchasing {
                        ProgressView()
                    }
                    Text("購入を復元")
                }
            }
            .buttonStyle(.bordered)
            .disabled(isPurchasing)
            Text("購入時と同じApple Accountで復元してください。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private func restorePurchases() {
        guard !isPurchasing else { return }
        isPurchasing = true
        let wasUnlocked = monetization.isPremiumUnlocked
        _Concurrency.Task {
            defer { isPurchasing = false }
            if await monetization.restorePurchases(), wasUnlocked {
                ToastManager.shared.show(emoji: "✓", message: String(localized: "購入を復元しました。"))
            }
        }
    }

    private func purchase(_ product: Product) {
        guard !isPurchasing else { return }
        isPurchasing = true
        _Concurrency.Task {
            defer { isPurchasing = false }
            _ = await monetization.purchase(product)
        }
    }
}

#Preview {
    PremiumPaywallView()
}
