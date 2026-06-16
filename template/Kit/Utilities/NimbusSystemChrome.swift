import UIKit

enum NimbusSystemChrome {
    static func apply() {
        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(hex: "#FFFFFF")
        tab.shadowColor = .clear
        for layout in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            layout.normal.iconColor = UIColor(hex: "#9499B0")
            layout.normal.titleTextAttributes = [.foregroundColor: UIColor(hex: "#9499B0")]
            layout.selected.iconColor = UIColor(hex: "#6C8EFF")
            layout.selected.titleTextAttributes = [.foregroundColor: UIColor(hex: "#6C8EFF")]
        }
        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tab
        tabBar.scrollEdgeAppearance = tab
        tabBar.isTranslucent = false
        tabBar.barTintColor = UIColor(hex: "#FFFFFF")
        tabBar.unselectedItemTintColor = UIColor(hex: "#9499B0")
        tabBar.tintColor = UIColor(hex: "#6C8EFF")

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(hex: "#F8F9FE")
        nav.titleTextAttributes = [.foregroundColor: UIColor(hex: "#2D3142")]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(hex: "#2D3142")]
        let navBar = UINavigationBar.appearance()
        navBar.standardAppearance = nav
        navBar.scrollEdgeAppearance = nav
        navBar.compactAppearance = nav
        navBar.tintColor = UIColor(hex: "#6C8EFF")

        UIBarButtonItem.appearance().tintColor = UIColor(hex: "#6C8EFF")
        UITableView.appearance().backgroundColor = UIColor(hex: "#F8F9FE")
    }
}

private extension UIColor {
    convenience init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: h).scanHexInt64(&v)
        self.init(
            red: CGFloat((v >> 16) & 0xFF) / 255,
            green: CGFloat((v >> 8) & 0xFF) / 255,
            blue: CGFloat(v & 0xFF) / 255,
            alpha: 1
        )
    }
}
