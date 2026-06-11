import SwiftUI

struct NewFeaturesSheet: View {
    let version: String
    let features: [(title: String, body: String, systemImage: String)]
    let onDismiss: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("鲁班锁 v\(version) 新功能")
                        .font(.title2.bold())
                        .padding(.top, 8)

                    ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: feature.systemImage)
                                .font(.title2)
                                .foregroundStyle(AppColors.brand)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(feature.title).font(.headline)
                                Text(feature.body).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.ok) {
                        onDismiss()
                        dismiss()
                    }
                }
            }
            .navigationTitle("新功能")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

enum WhatsNew {
    static let currentVersion = "1.1.0"

    /// Features shipped in the version that introduced this sheet.
    /// Bump `currentVersion` and the user will see the sheet once on next launch.
    static let currentFeatures: [(title: String, body: String, systemImage: String)] = [
        ("ZIP 格式备份", "现在可以与 Android 设备互相恢复备份", "archivebox.fill"),
        ("查看器内置顶", "在相簿内查看照片时可直接置顶", "pin.fill"),
        ("视频播放速度", "支持 0.25x – 2x 变速播放", "speedometer"),
        ("截屏保护", "启用后相册内容不会出现在截屏中", "eye.slash.fill"),
        ("删除相簿", "相簿详情页新增删除功能", "trash.fill")
    ]
}
