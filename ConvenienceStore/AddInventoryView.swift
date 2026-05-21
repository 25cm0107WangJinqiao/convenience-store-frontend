import SwiftUI

struct AddInventoryView: View {
    // 保存后的回调
    var onSave: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    // 输入字段
    @State private var productId = ""
    @State private var quantity = ""
    @State private var productionDate = Date()
    @State private var expiryDays = ""
    @State private var description = ""
    
    var body: some View {
        NavigationView {
            Form {
                // 商品信息
                Section(header: Text("商品情報")) {
                    TextField("商品ID", text: $productId)
                        .keyboardType(.numberPad)
                    TextField("数量", text: $quantity)
                        .keyboardType(.numberPad)
                }
                
                // 日期信息
                Section(header: Text("日付情報")) {
                    DatePicker("製造日", selection: $productionDate, displayedComponents: .date)
                    TextField("賞味期限（日数）", text: $expiryDays)
                        .keyboardType(.numberPad)
                }
                
                // 备注
                Section(header: Text("備考")) {
                    TextField("備考（任意）", text: $description)
                }
            }
            .navigationTitle("在庫を追加")
            .toolbar {
                // 取消按钮
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                // 保存按钮
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        Task {
                            let formatter = DateFormatter()
                            formatter.dateFormat = "yyyy-MM-dd"
                            let inventory = Inventory(
                                productId: Int(productId),
                                quantity: Int(quantity) ?? 0,
                                productionDate: formatter.string(from: productionDate),
                                expiryDays: Int(expiryDays) ?? 0,
                                description: description.isEmpty ? nil : description
                            )
                            try? await APIService.shared.createInventory(inventory: inventory)
                            onSave()
                            dismiss()
                        }
                    }
                    .disabled(productId.isEmpty || quantity.isEmpty || expiryDays.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddInventoryView(onSave: {})
}
