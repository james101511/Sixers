import Foundation

/// 行程標題裡出現這些字，就能用 Apple 地圖開啟。用中文標題比對，中英文介面都適用。
enum Places {
    private static let table: [(String, String)] = [
        ("抵達歐海爾", "O'Hare International Airport"), ("前往 ORD", "O'Hare International Airport Terminal 3"),
        ("Lula Cafe", "Lula Cafe, 2537 N Kedzie Blvd, Chicago"), ("芝加哥藝術博物館", "Art Institute of Chicago, 111 S Michigan Ave, Chicago"),
        ("Garrett", "Garrett Popcorn Shops, 625 N Michigan Ave, Chicago"), ("Labriola", "Labriola, 535 N Michigan Ave, Chicago"),
        ("Wicker Park", "Damen Blue Line Station, Chicago"), ("Al's", "Al's Italian Beef, 1079 W Taylor St, Chicago"),
        ("United Center", "United Center, Chicago"), ("籃網 @ 公牛", "United Center, Chicago"),
        ("晚餐：Fishtown", "Pizzeria Beddia, Philadelphia"), ("洛基階梯", "Philadelphia Museum of Art"), ("Zahav", "Zahav, Philadelphia"),
        ("獨立廳", "Independence Hall, Philadelphia"), ("Elfreth", "Elfreth's Alley, Philadelphia"), ("雷丁車站市場", "Reading Terminal Market, Philadelphia"),
        ("起司牛肉堡", "Pat's King of Steaks, Philadelphia"), ("Magic Gardens", "Philadelphia's Magic Gardens"),
        ("東州教養所", "Eastern State Penitentiary, Philadelphia"), ("前往球場", "Xfinity Mobile Arena, Philadelphia"), ("@ 七六人", "Xfinity Mobile Arena, Philadelphia"),
        ("30th Street", "30th Street Station, Philadelphia"), ("Union Station", "Union Station, Washington DC"),
        ("Canopy", "Canopy by Hilton Washington DC Embassy Row"), ("白宮", "The White House, Washington DC"),
        ("Dupont Circle", "Dupont Circle, Washington DC"), ("史密森尼", "National Air and Space Museum, Washington DC"),
        ("IAD", "Washington Dulles International Airport"), ("機場報到", "Washington Dulles International Airport")
    ]
    static func map(for key: String) -> URL? {
        guard let hit = table.first(where: { key.contains($0.0) }) else { return nil }
        var c = URLComponents(string: "https://maps.apple.com/")!
        c.queryItems = [URLQueryItem(name: "q", value: hit.1)]
        return c.url
    }
}
