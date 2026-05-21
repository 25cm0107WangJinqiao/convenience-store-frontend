import SwiftUI

struct AddProductView: View {
    // 保存后的回调
    var onSave: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    // 输入字段
    @State private var name = ""
    @State private var sellingPrice = ""
    @State private var costPrice = ""
    @State private var storageCondition = "常温"
    @State private var description = ""
    
    // 储存条件选项
    let storageOptions = ["常温", "冷蔵", "冷凍"]
    
    var body: some View {
        NavigationView {
            Form {
                // 基本信息
                Section(header: Text("基本情報")) {
                    TextField("商品名", text: $name)
                    TextField("売価", text: $sellingPrice)
                        .keyboardType(.decimalPad)
                    TextField("原価", text: $costPrice)
                        .keyboardType(.decimalPad)
                }
                
                // 保管条件
                Section(header: Text("保管条件")) {
                    Picker("保管条件", selection: $storageCondition) {
                        ForEach(storageOptions, id: \.self) { option in
                            Text(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // 商品説明
                Section(header: Text("商品説明")) {
                    TextField("説明（任意）", text: $description)
                }
            }
            .navigationTitle("商品を追加")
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
                            let product = Product(
                                name: name,
                                sellingPrice: Double(sellingPrice) ?? 0,
                                costPrice: Double(costPrice) ?? 0,
                                storageCondition: storageCondition,
                                description: description.isEmpty ? nil : description
                            )
                            try? await APIService.shared.createProduct(product: product)
                            onSave()
                            dismiss()
                        }
                    }
                    .disabled(name.isEmpty || sellingPrice.isEmpty || costPrice.isEmpty)
                }
            }
        }
    }
}
