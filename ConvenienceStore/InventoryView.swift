import SwiftUI

struct InventoryView: View {
    // 库存批次列表数据
    @State private var inventories: [Inventory] = []
    // 控制添加库存页面的显示
    @State private var showAddSheet = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(inventories) { inventory in
                    VStack(alignment: .leading, spacing: 4) {
                        // 商品ID和库存数量
                        HStack {
                            Text("商品ID: \(inventory.productId ?? 0)")
                                .font(.headline)
                            Spacer()
                            // 根据库存数量显示不同颜色
                            Text("在庫: \(inventory.quantity)")
                                .font(.headline)
                                .foregroundColor(stockColor(quantity: inventory.quantity))
                        }
                        // 生产日期和保质期
                        HStack {
                            Text("製造日: \(inventory.productionDate)")
                                .font(.caption)
                            Spacer()
                            Text("賞味期限: \(inventory.expiryDays)日")
                                .font(.caption)
                                // 根据剩余天数显示不同颜色
                                .foregroundColor(expiryColor(productionDate: inventory.productionDate, expiryDays: inventory.expiryDays))
                        }
                    }
                    .padding(.vertical, 4)
                }
                // 左滑删除
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            if let id = inventories[index].id {
                                try? await APIService.shared.deleteInventory(id: id)
                            }
                        }
                        await loadInventories()
                    }
                }
            }
            .navigationTitle("在庫管理")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddInventoryView(onSave: {
                    Task {
                        await loadInventories()
                    }
                })
            }
            .task {
                await loadInventories()
            }
        }
    }
    
    // 从后端获取所有库存批次
    func loadInventories() async {
        inventories = (try? await APIService.shared.fetchInventories()) ?? []
    }
    
    // 根据库存数量返回颜色
    func stockColor(quantity: Int) -> Color {
        if quantity <= 5 { return .red }
        if quantity <= 10 { return .orange }
        return .green
    }
    
    // 根据生产日期和保质期计算剩余天数并返回颜色
    func expiryColor(productionDate: String, expiryDays: Int) -> Color {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: productionDate) else { return .gray }
        let expiryDate = Calendar.current.date(byAdding: .day, value: expiryDays, to: date)!
        let remaining = Calendar.current.dateComponents([.day], from: Date(), to: expiryDate).day ?? 0
        if remaining <= 1 { return .red }
        if remaining <= 3 { return .orange }
        return .green
    }
}

#Preview {
    InventoryView()
}
