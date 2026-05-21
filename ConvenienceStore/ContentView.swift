import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            // 分类管理页面
            CategoryView()
                .tabItem {
                    Image(systemName: "tag")
                    Text("分類")
                }
            
            // 商品管理页面
            ProductView()
                .tabItem {
                    Image(systemName: "shippingbox")
                    Text("商品")
                }
            
            // 库存管理页面
            InventoryView()
                .tabItem {
                    Image(systemName: "tray.2")
                    Text("在庫")
                }
        }
    }
}

#Preview {
    ContentView()
}
