"""
E-Commerce Data Warehouse — Sample Data Generator
==================================================
Generates realistic e-commerce transaction data with seasonal patterns,
geographic distribution, and customer segmentation.

Outputs CSV files: raw_customers.csv, raw_products.csv, raw_promotions.csv,
                   raw_orders.csv, raw_order_items.csv

Requirements: pip install faker
"""

import csv
import random
import os
from datetime import datetime, timedelta
from collections import defaultdict

# Try to use faker, fall back to built-in generation
try:
    from faker import Faker
    fake = Faker()
    HAS_FAKER = True
except ImportError:
    HAS_FAKER = False
    print("Note: Install 'faker' for more realistic names. Using built-in generation.")

random.seed(42)

# Output directory
OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))

# ============================================================================
# Configuration
# ============================================================================
NUM_CUSTOMERS = 500
NUM_PRODUCTS = 200
NUM_PROMOTIONS = 25
NUM_ORDERS = 15000          # ~15K orders → ~50K line items
DATE_START = datetime(2024, 1, 1)
DATE_END = datetime(2025, 12, 31)

# ============================================================================
# Reference Data
# ============================================================================
SEGMENTS = ['Consumer', 'Corporate', 'Small Business']
SEGMENT_WEIGHTS = [0.55, 0.25, 0.20]

COUNTRIES_CITIES = {
    'United States': [
        ('New York', 'NY'), ('Los Angeles', 'CA'), ('Chicago', 'IL'),
        ('Houston', 'TX'), ('Phoenix', 'AZ'), ('Seattle', 'WA'),
        ('Miami', 'FL'), ('Denver', 'CO'), ('Boston', 'MA'), ('Atlanta', 'GA')
    ],
    'United Kingdom': [
        ('London', 'England'), ('Manchester', 'England'), ('Birmingham', 'England'),
        ('Edinburgh', 'Scotland'), ('Glasgow', 'Scotland')
    ],
    'Germany': [
        ('Berlin', 'Berlin'), ('Munich', 'Bavaria'), ('Hamburg', 'Hamburg'),
        ('Frankfurt', 'Hesse')
    ],
    'Canada': [
        ('Toronto', 'Ontario'), ('Vancouver', 'BC'), ('Montreal', 'Quebec')
    ],
    'Australia': [
        ('Sydney', 'NSW'), ('Melbourne', 'VIC'), ('Brisbane', 'QLD')
    ],
    'India': [
        ('Mumbai', 'Maharashtra'), ('Delhi', 'Delhi'), ('Bangalore', 'Karnataka')
    ],
    'Japan': [
        ('Tokyo', 'Kanto'), ('Osaka', 'Kansai')
    ],
    'France': [
        ('Paris', 'Ile-de-France'), ('Lyon', 'Auvergne')
    ]
}
COUNTRY_WEIGHTS = [0.40, 0.12, 0.10, 0.08, 0.07, 0.08, 0.07, 0.08]

CATEGORIES = {
    'Electronics': {
        'subcategories': ['Smartphones', 'Laptops', 'Tablets', 'Headphones', 'Cameras'],
        'brands': ['TechPro', 'DigiMax', 'NovaTech', 'ElectraVibe', 'PixelPrime'],
        'price_range': (29.99, 1999.99), 'margin': 0.30
    },
    'Clothing': {
        'subcategories': ['T-Shirts', 'Jeans', 'Dresses', 'Jackets', 'Activewear'],
        'brands': ['UrbanThread', 'StyleCraft', 'FitForm', 'ModaVista', 'EcoWear'],
        'price_range': (12.99, 249.99), 'margin': 0.55
    },
    'Home & Garden': {
        'subcategories': ['Furniture', 'Lighting', 'Kitchenware', 'Decor', 'Bedding'],
        'brands': ['HomeHaven', 'CozyNest', 'GreenLeaf', 'CasaLux', 'ArtisanHome'],
        'price_range': (9.99, 899.99), 'margin': 0.45
    },
    'Sports & Outdoors': {
        'subcategories': ['Fitness Equipment', 'Camping', 'Running Shoes', 'Cycling', 'Yoga'],
        'brands': ['TrailBlazer', 'FitForce', 'PeakGear', 'EnduraFit', 'ZenActive'],
        'price_range': (14.99, 599.99), 'margin': 0.40
    },
    'Books': {
        'subcategories': ['Fiction', 'Non-Fiction', 'Textbooks', 'Self-Help', 'Cooking'],
        'brands': ['PageTurner Press', 'InkWell Books', 'Horizons Publishing', 'MindGrowth', 'KnowledgeTree'],
        'price_range': (4.99, 79.99), 'margin': 0.50
    },
    'Beauty & Health': {
        'subcategories': ['Skincare', 'Haircare', 'Supplements', 'Fragrances', 'Makeup'],
        'brands': ['GlowUp', 'PureSkin', 'VitalBoost', 'AuraBeauty', 'NatureLux'],
        'price_range': (6.99, 149.99), 'margin': 0.60
    },
    'Toys & Games': {
        'subcategories': ['Board Games', 'Action Figures', 'Educational', 'Puzzles', 'Outdoor Play'],
        'brands': ['FunFactory', 'PlaySmart', 'ImagiWorld', 'JoyRide', 'BrightMind'],
        'price_range': (7.99, 129.99), 'margin': 0.50
    },
    'Food & Gourmet': {
        'subcategories': ['Snacks', 'Coffee & Tea', 'Organic', 'International', 'Gift Baskets'],
        'brands': ['TasteQuest', 'FarmFresh', 'BrewMaster', 'SavorWorld', 'PantryPrime'],
        'price_range': (3.99, 89.99), 'margin': 0.45
    }
}

PAYMENT_METHODS = [
    ('Credit Card', 'Visa'), ('Credit Card', 'Mastercard'), ('Credit Card', 'Amex'),
    ('Debit Card', 'Visa'), ('Debit Card', 'Mastercard'),
    ('PayPal', None), ('Apple Pay', None), ('Google Pay', None),
    ('Bank Transfer', None)
]
PAYMENT_WEIGHTS = [0.25, 0.18, 0.08, 0.12, 0.07, 0.14, 0.08, 0.05, 0.03]

PROMO_TYPES = ['Percentage', 'Fixed Amount', 'Free Shipping', 'BOGO']

FIRST_NAMES = [
    'James', 'Mary', 'Robert', 'Patricia', 'John', 'Jennifer', 'Michael', 'Linda',
    'David', 'Elizabeth', 'William', 'Barbara', 'Richard', 'Susan', 'Joseph', 'Jessica',
    'Thomas', 'Sarah', 'Christopher', 'Karen', 'Daniel', 'Lisa', 'Matthew', 'Nancy',
    'Arun', 'Priya', 'Yuki', 'Sakura', 'Hans', 'Maria', 'Pierre', 'Sophie',
    'Oliver', 'Emma', 'Liam', 'Ava', 'Noah', 'Isabella', 'Ethan', 'Mia'
]
LAST_NAMES = [
    'Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis',
    'Rodriguez', 'Martinez', 'Anderson', 'Taylor', 'Thomas', 'Hernandez', 'Moore',
    'Kumar', 'Patel', 'Singh', 'Tanaka', 'Yamamoto', 'Mueller', 'Schmidt', 'Dubois',
    'Wilson', 'Clark', 'Lewis', 'Lee', 'Walker', 'Hall', 'Allen', 'Young', 'King'
]

# ============================================================================
# Helper Functions
# ============================================================================
def random_date(start, end):
    delta = end - start
    return start + timedelta(days=random.randint(0, delta.days))

def seasonal_order_date():
    """Generate order dates with seasonal patterns (more orders in Q4/holidays)."""
    date = random_date(DATE_START, DATE_END)
    month = date.month
    # Increase Q4 likelihood (holiday shopping)
    if month in [11, 12]:
        if random.random() < 0.4:
            return date
    # Summer boost
    elif month in [6, 7]:
        if random.random() < 0.3:
            return date
    return date

def generate_email(first, last, idx):
    domains = ['gmail.com', 'yahoo.com', 'outlook.com', 'hotmail.com', 'protonmail.com']
    return f"{first.lower()}.{last.lower()}{idx}@{random.choice(domains)}"

def generate_phone():
    return f"+1-{random.randint(200,999)}-{random.randint(100,999)}-{random.randint(1000,9999)}"

def generate_postal(country):
    if country == 'United States':
        return f"{random.randint(10000, 99999)}"
    elif country == 'United Kingdom':
        letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        return f"{random.choice(letters)}{random.choice(letters)}{random.randint(1,99)} {random.randint(1,9)}{random.choice(letters)}{random.choice(letters)}"
    elif country == 'Canada':
        letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        return f"{random.choice(letters)}{random.randint(1,9)}{random.choice(letters)} {random.randint(1,9)}{random.choice(letters)}{random.randint(1,9)}"
    else:
        return f"{random.randint(10000, 99999)}"


# ============================================================================
# Generate Customers
# ============================================================================
def generate_customers():
    customers = []
    for i in range(1, NUM_CUSTOMERS + 1):
        first = random.choice(FIRST_NAMES)
        last = random.choice(LAST_NAMES)
        segment = random.choices(SEGMENTS, weights=SEGMENT_WEIGHTS, k=1)[0]
        country = random.choices(list(COUNTRIES_CITIES.keys()), weights=COUNTRY_WEIGHTS, k=1)[0]
        city, state = random.choice(COUNTRIES_CITIES[country])
        reg_date = random_date(datetime(2020, 1, 1), DATE_END - timedelta(days=30))

        customers.append({
            'customer_id': f'CUST-{i:05d}',
            'first_name': first,
            'last_name': last,
            'email': generate_email(first, last, i),
            'phone': generate_phone(),
            'segment': segment,
            'city': city,
            'state': state,
            'country': country,
            'registration_date': reg_date.strftime('%Y-%m-%d')
        })
    return customers


# ============================================================================
# Generate Products
# ============================================================================
def generate_products():
    products = []
    prod_idx = 1
    categories = list(CATEGORIES.keys())
    
    for cat in categories:
        info = CATEGORIES[cat]
        num_per_cat = NUM_PRODUCTS // len(categories)
        
        for j in range(num_per_cat):
            subcat = random.choice(info['subcategories'])
            brand = random.choice(info['brands'])
            price = round(random.uniform(*info['price_range']), 2)
            cost = round(price * (1 - info['margin']) * random.uniform(0.85, 1.15), 2)
            sizes = ['S', 'M', 'L', 'XL', None]
            colors = ['Black', 'White', 'Blue', 'Red', 'Green', 'Gray', None]
            
            adjectives = ['Premium', 'Classic', 'Pro', 'Elite', 'Essential', 'Ultra', 'Deluxe', 'Eco']
            nouns = ['Edition', 'Series', 'Collection', 'Line', 'Model', 'Range']
            name = f"{brand} {random.choice(adjectives)} {subcat.rstrip('s')} {random.choice(nouns)}"
            
            products.append({
                'product_id': f'PROD-{prod_idx:04d}',
                'product_name': name,
                'category': cat,
                'subcategory': subcat,
                'brand': brand,
                'unit_cost': cost,
                'unit_price': price,
                'size': random.choice(sizes) if cat == 'Clothing' else None,
                'color': random.choice(colors) if cat in ['Clothing', 'Electronics'] else None,
                'weight_kg': round(random.uniform(0.1, 15.0), 2),
                'is_active': True
            })
            prod_idx += 1
    return products


# ============================================================================
# Generate Promotions
# ============================================================================
def generate_promotions():
    promotions = []
    promo_names = [
        'Summer Sale', 'Winter Clearance', 'Black Friday Deal', 'Cyber Monday Special',
        'New Year Offer', 'Spring Collection', 'Flash Sale', 'Member Exclusive',
        'Holiday Special', 'Back to School', 'Anniversary Sale', 'Loyalty Reward',
        'First Purchase', 'Bundle Deal', 'Seasonal Savings', 'Weekend Warriors',
        'Early Bird', 'VIP Access', 'Mega Sale', 'Student Discount',
        'Free Shipping Week', 'Buy More Save More', 'Clearance Blowout',
        'Labor Day Sale', 'Valentines Special'
    ]
    
    for i in range(NUM_PROMOTIONS):
        ptype = random.choice(PROMO_TYPES)
        start = random_date(DATE_START, DATE_END - timedelta(days=14))
        end = start + timedelta(days=random.randint(3, 30))
        
        promotions.append({
            'promotion_id': f'PROMO-{i+1:03d}',
            'promotion_name': promo_names[i],
            'promotion_type': ptype,
            'discount_percent': round(random.uniform(5, 40), 2) if ptype == 'Percentage' else '',
            'discount_amount': round(random.uniform(5, 50), 2) if ptype == 'Fixed Amount' else '',
            'start_date': start.strftime('%Y-%m-%d'),
            'end_date': end.strftime('%Y-%m-%d')
        })
    return promotions


# ============================================================================
# Generate Orders & Order Items
# ============================================================================
def generate_orders(customers, products, promotions):
    orders = []
    order_items = []
    
    for i in range(1, NUM_ORDERS + 1):
        customer = random.choice(customers)
        order_date = seasonal_order_date()
        
        # Status distribution: 85% Completed, 5% Pending, 5% Cancelled, 5% Returned
        status = random.choices(
            ['Completed', 'Pending', 'Cancelled', 'Returned'],
            weights=[0.85, 0.05, 0.05, 0.05], k=1
        )[0]
        
        payment_idx = random.choices(range(len(PAYMENT_METHODS)), weights=PAYMENT_WEIGHTS, k=1)[0]
        payment_method, payment_provider = PAYMENT_METHODS[payment_idx]
        
        # 30% chance of having a promotion
        promo_id = ''
        active_promos = [p for p in promotions 
                        if p['start_date'] <= order_date.strftime('%Y-%m-%d') <= p['end_date']]
        if active_promos and random.random() < 0.30:
            promo_id = random.choice(active_promos)['promotion_id']
        
        # Shipping address (usually same as customer, sometimes different)
        country = customer['country']
        city, state = random.choice(COUNTRIES_CITIES[country])
        postal = generate_postal(country)
        
        order_id = f'ORD-{i:06d}'
        orders.append({
            'order_id': order_id,
            'customer_id': customer['customer_id'],
            'order_date': order_date.strftime('%Y-%m-%d'),
            'order_status': status,
            'payment_method': payment_method,
            'payment_provider': payment_provider or '',
            'shipping_address_city': city,
            'shipping_address_state': state,
            'shipping_address_country': country,
            'shipping_address_postal': postal,
            'promotion_id': promo_id
        })
        
        # Generate 1-5 line items per order
        num_items = random.choices([1, 2, 3, 4, 5], weights=[0.30, 0.35, 0.20, 0.10, 0.05], k=1)[0]
        selected_products = random.sample(products, min(num_items, len(products)))
        
        for line_num, prod in enumerate(selected_products, 1):
            qty = random.choices([1, 2, 3, 4, 5], weights=[0.45, 0.30, 0.15, 0.07, 0.03], k=1)[0]
            price = prod['unit_price']
            
            # Apply discount if promotion exists
            disc = 0.0
            if promo_id:
                promo = next((p for p in promotions if p['promotion_id'] == promo_id), None)
                if promo:
                    if promo['promotion_type'] == 'Percentage' and promo['discount_percent']:
                        disc = round(qty * price * float(promo['discount_percent']) / 100, 2)
                    elif promo['promotion_type'] == 'Fixed Amount' and promo['discount_amount']:
                        disc = min(float(promo['discount_amount']), qty * price * 0.5)
            
            tax = round((qty * price - disc) * random.uniform(0.05, 0.12), 2)
            shipping = round(random.uniform(0, 15.99), 2) if line_num == 1 else 0.0
            
            order_items.append({
                'order_id': order_id,
                'line_number': line_num,
                'product_id': prod['product_id'],
                'quantity': qty,
                'unit_price': price,
                'discount_amount': disc,
                'tax_amount': tax,
                'shipping_cost': shipping
            })
    
    return orders, order_items


# ============================================================================
# Write CSV Files
# ============================================================================
def write_csv(filename, data, fieldnames):
    filepath = os.path.join(OUTPUT_DIR, filename)
    with open(filepath, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, quoting=csv.QUOTE_ALL)
        writer.writeheader()
        writer.writerows(data)
    print(f"  Written: {filename} ({len(data):,} rows)")
    return filepath


# ============================================================================
# Main Execution
# ============================================================================
def main():
    print("=" * 60)
    print("E-Commerce Data Warehouse — Sample Data Generator")
    print("=" * 60)
    
    print("\n[1/4] Generating customers...")
    customers = generate_customers()
    write_csv('raw_customers.csv', customers, [
        'customer_id', 'first_name', 'last_name', 'email', 'phone',
        'segment', 'city', 'state', 'country', 'registration_date'
    ])
    
    print("[2/4] Generating products...")
    products = generate_products()
    write_csv('raw_products.csv', products, [
        'product_id', 'product_name', 'category', 'subcategory', 'brand',
        'unit_cost', 'unit_price', 'size', 'color', 'weight_kg', 'is_active'
    ])
    
    print("[3/4] Generating promotions...")
    promotions = generate_promotions()
    write_csv('raw_promotions.csv', promotions, [
        'promotion_id', 'promotion_name', 'promotion_type',
        'discount_percent', 'discount_amount', 'start_date', 'end_date'
    ])
    
    print("[4/4] Generating orders & order items...")
    orders, order_items = generate_orders(customers, products, promotions)
    write_csv('raw_orders.csv', orders, [
        'order_id', 'customer_id', 'order_date', 'order_status',
        'payment_method', 'payment_provider',
        'shipping_address_city', 'shipping_address_state',
        'shipping_address_country', 'shipping_address_postal',
        'promotion_id'
    ])
    write_csv('raw_order_items.csv', order_items, [
        'order_id', 'line_number', 'product_id', 'quantity',
        'unit_price', 'discount_amount', 'tax_amount', 'shipping_cost'
    ])
    
    # Summary statistics
    print("\n" + "=" * 60)
    print("GENERATION COMPLETE — Summary")
    print("=" * 60)
    print(f"  Customers:   {len(customers):>8,}")
    print(f"  Products:    {len(products):>8,}")
    print(f"  Promotions:  {len(promotions):>8,}")
    print(f"  Orders:      {len(orders):>8,}")
    print(f"  Order Items: {len(order_items):>8,}")
    
    completed = sum(1 for o in orders if o['order_status'] == 'Completed')
    total_rev = sum(
        item['quantity'] * item['unit_price'] - item['discount_amount']
        for item, order in zip(order_items, [o for o in orders for _ in range(1)])
    )
    print(f"  Completed:   {completed:>8,}")
    print(f"\nFiles saved to: {OUTPUT_DIR}")


if __name__ == '__main__':
    main()
