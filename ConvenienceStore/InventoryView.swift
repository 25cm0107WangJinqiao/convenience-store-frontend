import SwiftUI

struct InventoryView: View {
    // 库存批次列表数据
    @State private var inventories: [Inventory] = []
    // 低库存列表
    @State private var lowStockInventories: [Inventory] = []
    // 即将过期列表
    @State private var expiringSoonInventories: [Inventory] = []
    // 控制添加库存页面的显示
    @State private var showAddSheet = false
    // 控制入库/出库弹窗
    @State private var showStockAlert = false
    @State private var selectedInventory: Inventory?
    @State private var stockQuantity = ""
    // true=入库 false=出库
    @State private var isAdding = true
    
    var body: some View {
        NavigationView {
            List {
                // 即将过期警告区域
                if !expiringSoonInventories.isEmpty {
                    Section(header: Text("⚠️ 期限切れ間近").foregroundColor(.red)) {
                        ForEach(expiringSoonInventories) { inventory in
                            inventoryRow(inventory: inventory)
                                .listRowBackground(Color.red.opacity(0.1))
                        }
                    }
                }
                
                // 低库存警告区域
                if !lowStockInventories.isEmpty {
                    Section(header: Text("⚠️ 在庫不足").foregroundColor(.orange)) {
                        ForEach(lowStockInventories) { inventory in
                            inventoryRow(inventory: inventory)
                                .listRowBackground(Color.orange.opacity(0.1))
                        }
                    }
                }
                
                // 全部库存
                Section(header: Text("全在庫")) {
                    ForEach(inventories) { inventory in
                        inventoryRow(inventory: inventory)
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
            // 入库/出库弹窗
            .alert(isAdding ? "入庫" : "出庫", isPresented: $showStockAlert) {
                TextField("数量", text: $stockQuantity)
                    .keyboardType(.numberPad)
                Button("確定") {
                    Task {
                        if let id = selectedInventory?.id,
                           let qty = Int(stockQuantity) {
                            if isAdding {
                                try? await APIService.shared.addStock(id: id, quantity: qty)
                            } else {
                                try? await APIService.shared.reduceStock(id: id, quantity: qty)
                            }
                            stockQuantity = ""
                            await loadInventories()
                        }
                    }
                }
                Button("キャンセル", role: .cancel) {
                    stockQuantity = ""
                }
            }
            .task {
                await loadInventories()
            }
        }
    }
    
    // 库存行视图
    func inventoryRow(inventory: Inventory) -> some View {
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
            // 入库/出库按钮
            HStack {
                Button("入庫") {
                    selectedInventory = inventory
                    isAdding = true
                    showStockAlert = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                
                Button("出庫") {
                    selectedInventory = inventory
                    isAdding = false
                    showStockAlert = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(.vertical, 4)
    }
    
    // 从后端获取所有库存批次
    func loadInventories() async {
        inventories = (try? await APIService.shared.fetchInventories()) ?? []
        // 低库存警告（库存≤10）
        lowStockInventories = (try? await APIService.shared.fetchLowStock(threshold: 10)) ?? []
        // 即将过期（3天内）
        expiringSoonInventories = (try? await APIService.shared.fetchExpiringSoon()) ?? []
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
