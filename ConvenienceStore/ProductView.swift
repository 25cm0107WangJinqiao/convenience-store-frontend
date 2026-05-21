import SwiftUI

struct ProductView: View {
    // 商品列表数据
    @State private var products: [Product] = []
    // 控制添加商品页面的显示
    @State private var showAddSheet = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(products) { product in
                    VStack(alignment: .leading, spacing: 4) {
                        // 商品名称
                        Text(product.name)
                            .font(.headline)
                        // 售价和进价
                        HStack {
                            Text("売価: ¥\(product.sellingPrice, specifier: "%.0f")")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            Spacer()
                            Text("原価: ¥\(product.costPrice, specifier: "%.0f")")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        // 储存条件
                        Text("保管: \(product.storageCondition)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                // 左滑删除
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            if let id = products[index].id {
                                // 调用API删除商品
                                try? await APIService.shared.deleteProduct(id: id)
                            }
                        }
                        // 删除后重新加载列表
                        await loadProducts()
                    }
                }
            }
            .navigationTitle("商品管理")
            .toolbar {
                // 右上角添加按钮
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            // 添加商品页面
            .sheet(isPresented: $showAddSheet) {
                AddProductView(onSave: {
                    Task {
                        await loadProducts()
                    }
                })
            }
            // 页面加载时自动获取商品列表
            .task {
                await loadProducts()
            }
        }
    }
    
    // 从后端获取所有商品
    func loadProducts() async {
        products = (try? await APIService.shared.fetchProducts()) ?? []
    }
}

#Preview {
    ProductView()
}
