#if canImport(AppKit)
import SwiftUI

/// 设置页面
struct SettingsView: View {

    @ObservedObject var viewModel: ClipboardViewModel
    @AppStorage("clipkit.maxItems") private var maxItems = 500
    @AppStorage("clipkit.launchAtLogin") private var launchAtLogin = false
    @AppStorage("clipkit.ignorePasswords") private var ignorePasswords = true
    @AppStorage("clipkit.pollInterval") private var pollInterval = 0.3
    @AppStorage("clipkit.aiEnabled") private var aiEnabled = true
    @AppStorage("clipkit.settingsTab") private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            generalTab
                .tabItem {
                    Label {
                        Text(String(localized: "settings.general", defaultValue: "通用"))
                    } icon: {
                        Image(systemName: "gear")
                    }
                }
                .tag(0)

            appearanceTab
                .tabItem {
                    Label {
                        Text(String(localized: "settings.appearance", defaultValue: "外观"))
                    } icon: {
                        Image(systemName: "paintbrush")
                    }
                }
                .tag(1)

            aboutTab
                .tabItem {
                    Label {
                        Text(String(localized: "settings.about", defaultValue: "关于"))
                    } icon: {
                        Image(systemName: "info.circle")
                    }
                }
                .tag(2)
        }
        .frame(width: 420, height: 340)
    }

    // MARK: - General Tab

    private var generalTab: some View {
        Form {
            Section(String(localized: "settings.section.launch", defaultValue: "启动")) {
                Toggle(String(localized: "settings.launchAtLogin", defaultValue: "开机自动启动"), isOn: $launchAtLogin)
            }

            Section(String(localized: "settings.section.history", defaultValue: "历史记录")) {
                Stepper(String(format: String(localized: "settings.maxItems", defaultValue: "最多保留 %d 条"), maxItems), value: $maxItems, in: 100...5000, step: 100)

                Toggle(String(localized: "settings.ignorePasswords", defaultValue: "自动忽略密码内容"), isOn: $ignorePasswords)
                    .help(String(localized: "settings.ignorePasswords.help", defaultValue: "密码管理器复制的临时内容不会被记录"))
            }

            Section(String(localized: "settings.section.monitor", defaultValue: "监听")) {
                Slider(value: $pollInterval, in: 0.1...2.0, step: 0.1) {
                    Text(String(localized: "settings.checkInterval", defaultValue: "检查间隔"))
                } minimumValueLabel: {
                    Text(String(localized: "settings.interval.min", defaultValue: "0.1s"))
                        .font(.caption2)
                } maximumValueLabel: {
                    Text(String(localized: "settings.interval.max", defaultValue: "2.0s"))
                        .font(.caption2)
                }
            }

            Section(String(localized: "settings.aiEnabled", defaultValue: "启用 AI 增强")) {
                Toggle(String(localized: "settings.aiEnabled", defaultValue: "启用 AI 增强"), isOn: $aiEnabled)
                Text(String(localized: "settings.aiUnavailable", defaultValue: "当前系统不支持 Apple 智能，AI 功能将自动降级为仅 JSON 美化。"))
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }

            Section(String(localized: "settings.section.data", defaultValue: "数据")) {
                Button(String(localized: "settings.clearAll", defaultValue: "清除所有记录")) {
                    viewModel.clearAll(keepPinned: false)
                }
                .foregroundColor(.red)
            }
        }
        .padding()
    }

    // MARK: - Appearance Tab（外观 / 停留位置）

    private var appearanceTab: some View {
        @AppStorage("clipkit.panelPosition") var positionRaw = PanelPosition.bottom.rawValue
        let current = PanelPosition(rawValue: positionRaw) ?? .bottom

        return Form {
            Section(String(localized: "settings.position.section", defaultValue: "停留位置")) {
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 10
                ) {
                    ForEach(PanelPosition.allCases) { p in
                        Button {
                            positionRaw = p.rawValue
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: p.icon)
                                    .font(.system(size: 18))
                                Text(p.displayName)
                                    .font(.system(size: 11))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(10)
                            .background(
                                current == p
                                ? Color.accentColor.opacity(0.25)
                                : Color.gray.opacity(0.12)
                            )
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(String(localized: "settings.position.hint", defaultValue: "面板停靠在屏幕的位置；上/下为全宽横条，左/右为全高竖条。"))
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }

    // MARK: - About Tab

    private var aboutTab: some View {
        VStack(spacing: 16) {
            Image(systemName: "clipboard")
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("ClipKit")
                .font(.title2.bold())

            Text(String(localized: "about.subtitle", defaultValue: "开源剪贴板管理器"))
                .font(.caption)
                .foregroundColor(.secondary)

            Text("MIT License")
                .font(.caption2)
                .foregroundColor(.secondary)

            Spacer()

            Link(String(localized: "about.github", defaultValue: "GitHub 仓库"), destination: URL(string: "https://github.com/yourname/clipkit")!)
                .font(.caption)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#endif
