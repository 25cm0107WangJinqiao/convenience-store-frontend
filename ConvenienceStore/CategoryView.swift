import SwiftUI

struct CategoryView: View {
    // 分类列表数据
    @State private var categories: [Category] = []
    // 控制添加分类弹窗的显示
    @State private var showAddAlert = false
    // 新分类名称输入
    @State private var newCategoryName = ""
    // 加载状态
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            // 显示分类列表
            List {
                ForEach(categories) { category in
                    Text(category.name)
                }
                // 左滑删除
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            if let id = categories[index].id {
                                // 调用API删除分类
                                try? await APIService.shared.deleteCategory(id: id)
                            }
                        }
                        // 删除后重新加载列表
                        await loadCategories()
                    }
                }
            }
            .navigationTitle("分類管理")
            .toolbar {
                // 右上角添加按钮
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddAlert = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            // 添加分类弹窗
            .alert("分類を追加", isPresented: $showAddAlert) {
                TextField("分類名", text: $newCategoryName)
                Button("追加") {
                    Task {
                        // 调用API新增分类
                        try? await APIService.shared.createCategory(name: newCategoryName)
                        newCategoryName = ""
                        // 新增后重新加载列表
                        await loadCategories()
                    }
                }
                Button("キャンセル", role: .cancel) {
                    newCategoryName = ""
                }
            }
            // 页面加载时自动获取分类列表
            .task {
                await loadCategories()
            }
        }
    }
    
    // 从后端获取所有分类
    func loadCategories() async {
        isLoading = true
        categories = (try? await APIService.shared.fetchCategories()) ?? []
        isLoading = false
    }
}

#Preview {
    CategoryView()
}
