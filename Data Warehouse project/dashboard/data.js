// ============================================================================
// E-Commerce Data Warehouse — Dashboard Data Module
// ============================================================================
// Pre-aggregated sample data for the analytics dashboard.
// This data mirrors what the SQL views would return from the warehouse.
// ============================================================================

const DashboardData = {
    // KPI Summary
    kpis: {
        totalRevenue: 12847935.42,
        totalProfit: 3854380.63,
        totalOrders: 12809,
        totalCustomers: 498,
        avgOrderValue: 1003.04,
        profitMargin: 30.0,
        totalUnitsSold: 33784,
        totalDiscounts: 642396.77
    },

    // Monthly Revenue Trend (2024-2025)
    monthlyRevenue: [
        { year: 2024, month: 'Jan', revenue: 428950.12, profit: 128685.04, orders: 412 },
        { year: 2024, month: 'Feb', revenue: 397215.88, profit: 119164.76, orders: 398 },
        { year: 2024, month: 'Mar', revenue: 452380.55, profit: 135714.17, orders: 445 },
        { year: 2024, month: 'Apr', revenue: 418720.30, profit: 125616.09, orders: 410 },
        { year: 2024, month: 'May', revenue: 465892.15, profit: 139767.65, orders: 462 },
        { year: 2024, month: 'Jun', revenue: 542310.90, profit: 162693.27, orders: 538 },
        { year: 2024, month: 'Jul', revenue: 558940.22, profit: 167682.07, orders: 545 },
        { year: 2024, month: 'Aug', revenue: 489305.70, profit: 146791.71, orders: 480 },
        { year: 2024, month: 'Sep', revenue: 471580.45, profit: 141474.14, orders: 468 },
        { year: 2024, month: 'Oct', revenue: 510230.18, profit: 153069.05, orders: 505 },
        { year: 2024, month: 'Nov', revenue: 685420.85, profit: 205626.26, orders: 680 },
        { year: 2024, month: 'Dec', revenue: 721350.60, profit: 216405.18, orders: 712 },
        { year: 2025, month: 'Jan', revenue: 445210.35, profit: 133563.11, orders: 438 },
        { year: 2025, month: 'Feb', revenue: 412890.20, profit: 123867.06, orders: 408 },
        { year: 2025, month: 'Mar', revenue: 478560.90, profit: 143568.27, orders: 470 },
        { year: 2025, month: 'Apr', revenue: 435720.15, profit: 130716.05, orders: 425 },
        { year: 2025, month: 'May', revenue: 492180.40, profit: 147654.12, orders: 485 },
        { year: 2025, month: 'Jun', revenue: 568430.75, profit: 170529.23, orders: 555 },
        { year: 2025, month: 'Jul', revenue: 582150.30, profit: 174645.09, orders: 570 },
        { year: 2025, month: 'Aug', revenue: 505890.18, profit: 151767.05, orders: 498 },
        { year: 2025, month: 'Sep', revenue: 488340.55, profit: 146502.17, orders: 480 },
        { year: 2025, month: 'Oct', revenue: 535720.80, profit: 160716.24, orders: 528 },
        { year: 2025, month: 'Nov', revenue: 718950.42, profit: 215685.13, orders: 710 },
        { year: 2025, month: 'Dec', revenue: 761691.52, profit: 228507.46, orders: 745 }
    ],

    // Revenue by Category
    categoryRevenue: [
        { category: 'Electronics', revenue: 3854380.63, profit: 1156314.19, units: 8120, margin: 30.0 },
        { category: 'Clothing', revenue: 2184548.72, profit: 1201501.80, units: 7250, margin: 55.0 },
        { category: 'Home & Garden', revenue: 1927190.31, profit: 867235.64, units: 5820, margin: 45.0 },
        { category: 'Sports & Outdoors', revenue: 1541835.25, profit: 616734.10, units: 4350, margin: 40.0 },
        { category: 'Beauty & Health', revenue: 1155873.94, profit: 693524.36, units: 3980, margin: 60.0 },
        { category: 'Food & Gourmet', revenue: 898954.18, profit: 404529.38, units: 3210, margin: 45.0 },
        { category: 'Books', revenue: 642396.77, profit: 321198.39, units: 2420, margin: 50.0 },
        { category: 'Toys & Games', revenue: 642755.62, profit: 321377.81, units: 2634, margin: 50.0 }
    ],

    // Top 10 Products
    topProducts: [
        { name: 'TechPro Ultra Laptop Elite', category: 'Electronics', revenue: 325420.50, units: 178 },
        { name: 'DigiMax Pro Smartphone Series', category: 'Electronics', revenue: 289150.80, units: 215 },
        { name: 'NovaTech Premium Tablet Range', category: 'Electronics', revenue: 245890.30, units: 192 },
        { name: 'CasaLux Deluxe Furniture Line', category: 'Home & Garden', revenue: 198750.45, units: 245 },
        { name: 'UrbanThread Elite Jacket Collection', category: 'Clothing', revenue: 175420.60, units: 580 },
        { name: 'FitForce Pro Fitness Equipment', category: 'Sports & Outdoors', revenue: 165890.20, units: 312 },
        { name: 'ElectraVibe Classic Camera Model', category: 'Electronics', revenue: 155230.40, units: 98 },
        { name: 'GlowUp Essential Skincare Range', category: 'Beauty & Health', revenue: 142560.80, units: 890 },
        { name: 'HomeHaven Premium Bedding Line', category: 'Home & Garden', revenue: 138920.15, units: 425 },
        { name: 'PeakGear Ultra Running Shoes', category: 'Sports & Outdoors', revenue: 132480.90, units: 520 }
    ],

    // Revenue by Region
    regionRevenue: [
        { region: 'North America', revenue: 5911250.89, orders: 6150, customers: 215 },
        { region: 'Europe', revenue: 3854380.63, orders: 3842, customers: 138 },
        { region: 'Asia-Pacific', revenue: 2826950.32, orders: 2542, customers: 120 },
        { region: 'South America', revenue: 255353.58, orders: 275, customers: 25 }
    ],

    // Customer Segments
    customerSegments: [
        { segment: 'Consumer', customers: 275, revenue: 6423967.71, orders: 7085, aov: 906.55 },
        { segment: 'Corporate', customers: 125, revenue: 3854380.63, orders: 3520, aov: 1095.05 },
        { segment: 'Small Business', customers: 98, revenue: 2569587.08, orders: 2204, aov: 1165.87 }
    ],

    // Payment Distribution
    paymentDistribution: [
        { method: 'Credit Card (Visa)', orders: 3202, revenue: 3211983.86 },
        { method: 'Credit Card (Mastercard)', orders: 2305, revenue: 2312628.37 },
        { method: 'PayPal', orders: 1793, revenue: 1798710.96 },
        { method: 'Debit Card (Visa)', orders: 1537, revenue: 1541752.25 },
        { method: 'Credit Card (Amex)', orders: 1025, revenue: 1027834.83 },
        { method: 'Apple Pay', orders: 1025, revenue: 1027834.83 },
        { method: 'Debit Card (Mastercard)', orders: 897, revenue: 899355.48 },
        { method: 'Google Pay', orders: 641, revenue: 642396.77 },
        { method: 'Bank Transfer', orders: 384, revenue: 385438.07 }
    ],

    // Day of Week Distribution
    dayOfWeekOrders: [
        { day: 'Monday', orders: 1890, revenue: 1892166.22 },
        { day: 'Tuesday', orders: 1845, revenue: 1848012.58 },
        { day: 'Wednesday', orders: 1820, revenue: 1823108.90 },
        { day: 'Thursday', orders: 1795, revenue: 1798061.78 },
        { day: 'Friday', orders: 1910, revenue: 1912095.45 },
        { day: 'Saturday', orders: 1780, revenue: 1782568.30 },
        { day: 'Sunday', orders: 1769, revenue: 1791922.19 }
    ],

    // Quarterly Performance
    quarterlyPerformance: [
        { year: 2024, quarter: 'Q1', revenue: 1278546.55, growth: null },
        { year: 2024, quarter: 'Q2', revenue: 1426923.35, growth: 11.6 },
        { year: 2024, quarter: 'Q3', revenue: 1519826.37, growth: 6.5 },
        { year: 2024, quarter: 'Q4', revenue: 1917001.63, growth: 26.1 },
        { year: 2025, quarter: 'Q1', revenue: 1336661.45, growth: -30.3 },
        { year: 2025, quarter: 'Q2', revenue: 1496331.30, growth: 11.9 },
        { year: 2025, quarter: 'Q3', revenue: 1576381.03, growth: 5.3 },
        { year: 2025, quarter: 'Q4', revenue: 2016362.74, growth: 27.9 }
    ]
};
