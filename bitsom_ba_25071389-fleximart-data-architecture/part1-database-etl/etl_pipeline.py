"""
ETL Pipeline for FlexiMart Data - SQLite Version (WORKING VERSION)
Purpose: Clean messy CSV data and load into SQLite database
"""

import pandas as pd
import sqlite3
import re
import os
from datetime import datetime
from pathlib import Path

# ==================== SETUP ====================
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_PATH = Path(SCRIPT_DIR)

DB_PATH = str(Path(SCRIPT_DIR) / 'fleximart.db')
REPORT_FILE = os.path.join(SCRIPT_DIR, 'data_quality_report.txt')

print(f"Script directory: {SCRIPT_DIR}")
print(f"Looking for CSVs in: {DATA_PATH}\n")

# ==================== REPORT CLASS ====================
class DataQualityReport:
    def __init__(self):
        self.metrics = {
            'customers': {'processed': 0, 'duplicates': 0, 'missing_emails': 0, 'loaded': 0},
            'products': {'processed': 0, 'missing_prices': 0, 'missing_stock': 0, 'loaded': 0},
            'orders': {'processed': 0, 'duplicates': 0, 'invalid': 0, 'loaded': 0}
        }
    
    def report(self):
        txt = "="*70 + "\n"
        txt += "DATA QUALITY REPORT - FlexiMart ETL Pipeline\n"
        txt += f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
        txt += "="*70 + "\n\n"
        
        for table, metrics in self.metrics.items():
            txt += f"\n{table.upper()}:\n"
            for k, v in metrics.items():
                txt += f"  • {k}: {v}\n"
        
        txt += "\n" + "="*70 + "\nETL Completed!\n" + "="*70
        return txt

# ==================== TRANSFORMATION FUNCTIONS ====================
def standardize_phone(phone):
    if pd.isna(phone) or str(phone).strip() == '':
        return None
    phone_str = str(phone).strip()
    phone_clean = re.sub(r'[\s\-]', '', phone_str)
    phone_clean = re.sub(r'^\+91', '', phone_clean)
    phone_clean = re.sub(r'^0', '', phone_clean)
    if len(phone_clean) == 10 and phone_clean.isdigit():
        return f"+91-{phone_clean}"
    return None

def standardize_date(date_str):
    if pd.isna(date_str) or str(date_str).strip() == '':
        return None
    date_str = str(date_str).strip()
    formats = ['%Y-%m-%d', '%d/%m/%Y', '%m-%d-%Y', '%d-%m-%Y']
    for fmt in formats:
        try:
            return datetime.strptime(date_str, fmt).strftime('%Y-%m-%d')
        except:
            pass
    return None

def standardize_category(cat):
    if pd.isna(cat) or str(cat).strip() == '':
        return 'General'
    return str(cat).strip().title()

# ==================== ETL CLASS ====================
class ETL:
    def __init__(self):
        self.conn = None
        self.cursor = None
        self.report = DataQualityReport()
        self.connect()
    
    def connect(self):
        try:
            self.conn = sqlite3.connect(DB_PATH)
            self.cursor = self.conn.cursor()
            print("Database connected\n")
        except Exception as e:
            print(f"Error: {e}")
            raise
    
    def create_tables(self):
        print("Creating tables...")
        self.cursor.execute("DROP TABLE IF EXISTS order_items")
        self.cursor.execute("DROP TABLE IF EXISTS orders")
        self.cursor.execute("DROP TABLE IF EXISTS products")
        self.cursor.execute("DROP TABLE IF EXISTS customers")
        
        self.cursor.execute('''CREATE TABLE customers (
            customer_id INTEGER PRIMARY KEY,
            first_name TEXT,
            last_name TEXT,
            email TEXT,
            phone TEXT,
            city TEXT,
            registration_date DATE
        )''')
        
        self.cursor.execute('''CREATE TABLE products (
            product_id INTEGER PRIMARY KEY,
            product_name TEXT,
            category TEXT,
            price REAL,
            stock_quantity INTEGER
        )''')
        
        self.cursor.execute('''CREATE TABLE orders (
            order_id INTEGER PRIMARY KEY,
            customer_id INTEGER,
            order_date DATE,
            total_amount REAL,
            status TEXT
        )''')
        
        self.cursor.execute('''CREATE TABLE order_items (
            order_item_id INTEGER PRIMARY KEY,
            order_id INTEGER,
            product_id INTEGER,
            quantity INTEGER,
            unit_price REAL,
            subtotal REAL
        )''')
        
        self.conn.commit()
        print("Tables created\n")
    
    def run(self):
        try:
            self.create_tables()
            
            # CUSTOMERS
            print("CUSTOMERS: Reading...")
            df_c = pd.read_csv(DATA_PATH / 'customers_raw.csv')
            self.report.metrics['customers']['processed'] = len(df_c)
            
            print("CUSTOMERS: Cleaning...")
            df_c_clean = df_c.drop_duplicates(subset=['customer_id'], keep='first')
            self.report.metrics['customers']['duplicates'] = len(df_c) - len(df_c_clean)
            
            missing_emails = df_c_clean['email'].isna().sum()
            for idx in df_c_clean[df_c_clean['email'].isna()].index:
                df_c_clean.at[idx, 'email'] = f"customer{idx}@fleximart.com"
            self.report.metrics['customers']['missing_emails'] = missing_emails
            
            df_c_clean['phone'] = df_c_clean['phone'].apply(standardize_phone)
            df_c_clean['registration_date'] = df_c_clean['registration_date'].apply(standardize_date)
            df_c_clean['city'] = df_c_clean['city'].str.title()
            
            print("CUSTOMERS: Loading...")
            for i, row in df_c_clean.iterrows():
                self.cursor.execute('''INSERT INTO customers VALUES (?,?,?,?,?,?,?)''', (
                    i+1, row['first_name'], row['last_name'], row['email'],
                    row['phone'], row['city'], row['registration_date']
                ))
            self.conn.commit()
            self.report.metrics['customers']['loaded'] = len(df_c_clean)
            print(f"Loaded {len(df_c_clean)} customers\n")
            
            # PRODUCTS
            print("PRODUCTS: Reading...")
            df_p = pd.read_csv(DATA_PATH / 'products_raw.csv')
            self.report.metrics['products']['processed'] = len(df_p)
            
            print("PRODUCTS: Cleaning...")
            df_p['category'] = df_p['category'].apply(standardize_category)
            
            missing_prices = df_p['price'].isna().sum()
            avg_price = df_p[df_p['price'].notna()]['price'].mean()
            df_p['price'].fillna(avg_price, inplace=True)
            self.report.metrics['products']['missing_prices'] = missing_prices
            
            missing_stock = df_p['stock_quantity'].isna().sum()
            df_p['stock_quantity'].fillna(0, inplace=True)
            self.report.metrics['products']['missing_stock'] = missing_stock
            
            print("PRODUCTS: Loading...")
            for i, row in df_p.iterrows():
                self.cursor.execute('''INSERT INTO products VALUES (?,?,?,?,?)''', (
                    i+1, row['product_name'], row['category'], row['price'], int(row['stock_quantity'])
                ))
            self.conn.commit()
            self.report.metrics['products']['loaded'] = len(df_p)
            print(f"Loaded {len(df_p)} products\n")
            
            # SALES
            print("SALES: Reading...")
            df_s = pd.read_csv(DATA_PATH / 'sales_raw.csv')
            self.report.metrics['orders']['processed'] = len(df_s)
            
            print("SALES: Cleaning...")
            df_s_clean = df_s.drop_duplicates(subset=['transaction_id'], keep='first')
            self.report.metrics['orders']['duplicates'] = len(df_s) - len(df_s_clean)
            
            before = len(df_s_clean)
            df_s_clean = df_s_clean.dropna(subset=['customer_id', 'product_id'])
            self.report.metrics['orders']['invalid'] = before - len(df_s_clean)
            
            df_s_clean['transaction_date'] = df_s_clean['transaction_date'].apply(standardize_date)
            
            print("SALES: Loading...")
            for i, row in df_s_clean.iterrows():
                self.cursor.execute('''INSERT INTO order_items VALUES (?,?,?,?,?,?)''', (
                    i+1, i+1, int(row['product_id']), int(row['quantity']),
                    float(row['unit_price']), float(row['quantity']) * float(row['unit_price'])
                ))
            self.conn.commit()
            self.report.metrics['orders']['loaded'] = len(df_s_clean)
            print(f"Loaded {len(df_s_clean)} orders\n")
            
            # SAVE REPORT
            with open(REPORT_FILE, 'w') as f:
                f.write(self.report.report())
            
            print("Report saved to data_quality_report.txt")
            print("\n" + self.report.report())
            
        except Exception as e:
            print(f"\nERROR: {e}")
            import traceback
            traceback.print_exc()
        finally:
            if self.cursor:
                self.cursor.close()
            if self.conn:
                self.conn.close()

# ==================== RUN ====================
if __name__ == '__main__':
    etl = ETL()
    etl.run()
    print("\nETL Pipeline Complete!")
