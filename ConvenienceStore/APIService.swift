import Foundation

// 后端API的基础URL
let baseURL = "http://localhost:8080/api"

// 分类模型，对应后端的Category
struct Category: Codable, Identifiable {
    var id: Int?
    var name: String
    var createdAt: String?
}

// 商品模型，对应后端的Product
struct Product: Codable, Identifiable {
    var id: Int?
    var categoryId: Int?
    var name: String
    var sellingPrice: Double
    var costPrice: Double
    var storageCondition: String
    var imageUrl: String?
    var description: String?
    var createdAt: String?
    var updatedAt: String?
}

// 库存批次模型，对应后端的Inventory
struct Inventory: Codable, Identifiable {
    var id: Int?
    var productId: Int?
    var quantity: Int
    var productionDate: String
    var expiryDays: Int
    var description: String?
    var createdAt: String?
    var updatedAt: String?
}

// 负责和后端API通信的类
class APIService {
    static let shared = APIService()
    
    // 查询所有分类
    func fetchCategories() async throws -> [Category] {
        let url = URL(string: "\(baseURL)/categories")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Category].self, from: data)
    }
    
    // 新增分类
    func createCategory(name: String) async throws {
        let url = URL(string: "\(baseURL)/categories")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["name": name]
        request.httpBody = try JSONEncoder().encode(body)
        try await URLSession.shared.data(for: request)
    }
    
    // 删除分类
    func deleteCategory(id: Int) async throws {
        let url = URL(string: "\(baseURL)/categories/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        try await URLSession.shared.data(for: request)
    }
    
    
    
    
    // 查询所有商品
    func fetchProducts() async throws -> [Product] {
        let url = URL(string: "\(baseURL)/products")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Product].self, from: data)
    }

    // 新增商品
    func createProduct(product: Product) async throws {
        let url = URL(string: "\(baseURL)/products")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(product)
        try await URLSession.shared.data(for: request)
    }

    // 删除商品
    func deleteProduct(id: Int) async throws {
        let url = URL(string: "\(baseURL)/products/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        try await URLSession.shared.data(for: request)
    }
    
    
    
    
    // 查询所有库存批次
    func fetchInventories() async throws -> [Inventory] {
        let url = URL(string: "\(baseURL)/inventories")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Inventory].self, from: data)
    }

    // 新增库存批次
    func createInventory(inventory: Inventory) async throws {
        let url = URL(string: "\(baseURL)/inventories")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(inventory)
        try await URLSession.shared.data(for: request)
    }

    // 删除库存批次
    func deleteInventory(id: Int) async throws {
        let url = URL(string: "\(baseURL)/inventories/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        try await URLSession.shared.data(for: request)
    }
    
    
    
    // 入库
    func addStock(id: Int, quantity: Int) async throws {
        let url = URL(string: "\(baseURL)/inventories/\(id)/add-stock?quantity=\(quantity)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        try await URLSession.shared.data(for: request)
    }

    // 出库
    func reduceStock(id: Int, quantity: Int) async throws {
        let url = URL(string: "\(baseURL)/inventories/\(id)/reduce-stock?quantity=\(quantity)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        try await URLSession.shared.data(for: request)
    }

    // 查询低库存
    func fetchLowStock(threshold: Int) async throws -> [Inventory] {
        let url = URL(string: "\(baseURL)/inventories/low-stock?threshold=\(threshold)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Inventory].self, from: data)
    }

    // 查询即将过期
    func fetchExpiringSoon() async throws -> [Inventory] {
        let url = URL(string: "\(baseURL)/inventories/expiring-soon")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Inventory].self, from: data)
    }
    
    
    
}
