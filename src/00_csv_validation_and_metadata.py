import pandas as pd
import os
import json

current_dir = os.getcwd()
PROJECT_ROOT = os.path.dirname(current_dir) if os.path.basename(current_dir) in ['src', 'notebooks'] else current_dir

DATA_RAW_DIR = os.path.join(PROJECT_ROOT, 'data', 'raw')

os.makedirs(DATA_RAW_DIR, exist_ok=True)

EXPECTED_FILES = {
    'orders.csv': ['order_id', 'customer_id', 'order_status', 'purchase_ts'],
    'order_items.csv': ['order_id', 'item_seq', 'product_id', 'price'],
    'customers.csv': ['customer_id', 'city', 'state'],
    'locations.csv': ['location_id', 'latitude', 'longitude'],
    'products.csv': ['product_id', 'category'],
    'sellers.csv': ['seller_id', 'city', 'state']
}

validation_results = []

for file_name, expected_columns in EXPECTED_FILES.items():
    file_path = os.path.join(DATA_RAW_DIR, file_name)
    
    if not os.path.exists(file_path):
        validation_results.append({'file': file_name, 'status': 'Missing'})
        continue
        
    try:
        df = pd.read_csv(file_path)
        missing_cols = [col for col in expected_columns if col not in df.columns]
        
        if missing_cols:
            validation_results.append({'file': file_name, 'status': 'Invalid Schema'})
        else:
            validation_results.append({'file': file_name, 'status': 'Passed'})
            
    except Exception as e:
        validation_results.append({'file': file_name, 'status': 'Read Error'})

pd.DataFrame(validation_results)

orders_path = os.path.join(DATA_RAW_DIR, 'orders.csv')
locations_path = os.path.join(DATA_RAW_DIR, 'locations.csv')

try:
    orders_df = pd.read_csv(orders_path)
    orders_df['purchase_ts'] = pd.to_datetime(orders_df['purchase_ts'], errors='coerce')
    start_date = orders_df['purchase_ts'].min().strftime('%Y-%m-%d')
    end_date = orders_df['purchase_ts'].max().strftime('%Y-%m-%d')

    locations_df = pd.read_csv(locations_path)
    locations_list = locations_df[['location_id', 'latitude', 'longitude']].to_dict('records')

    metadata = {
        "start_date": start_date,
        "end_date": end_date,
        "locations": locations_list
    }

    metadata_path = os.path.join(DATA_RAW_DIR, 'extraction_params.json')
    with open(metadata_path, 'w') as f:
        json.dump(metadata, f, indent=4)
        
    
except Exception as e:
    print(f"Error generating metadata: {e}")