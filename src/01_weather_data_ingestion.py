import json
import os
import pandas as pd
import requests

current_dir = os.getcwd()
PROJECT_ROOT = os.path.dirname(current_dir) if os.path.basename(current_dir) in ['src', 'notebooks'] else current_dir
DATA_RAW_DIR = os.path.join(PROJECT_ROOT, 'data', 'raw')

params_path = os.path.join(DATA_RAW_DIR, 'extraction_params.json')

if os.path.exists(params_path):
    with open(params_path, 'r') as f:
        extraction_params = json.load(f)
    print("Loaded extraction_params.json successfully:")
    print(f"Start Date: {extraction_params.get('start_date')}")
    print(f"End Date: {extraction_params.get('end_date')}")
    print(f"Total Locations to process: {len(extraction_params.get('locations', []))}")
else:
    print("extraction_params.json not found in raw data directory.")

weather_records = []

start_date = extraction_params.get('start_date')
end_date = extraction_params.get('end_date')

for loc in extraction_params.get('locations', []):
    loc_id = loc['location_id']
    lat = loc['latitude']
    lon = loc['longitude']
    
    url = f"https://archive-api.open-meteo.com/v1/archive?latitude={lat}&longitude={lon}&start_date={start_date}&end_date={end_date}&daily=temperature_2m_max,temperature_2m_min,precipitation_sum&timezone=auto"
    
    try:
        response = requests.get(url)
        if response.status_code == 200:
            data = response.json()
            daily_data = data.get('daily', {})
            
            dates = daily_data.get('time', [])
            temp_maxs = daily_data.get('temperature_2m_max', [])
            temp_mins = daily_data.get('temperature_2m_min', [])
            precips = daily_data.get('precipitation_sum', [])
            
            for i in range(len(dates)):
                weather_records.append({
                    'location_id': loc_id,
                    'weather_date': dates[i],
                    'temp_max_c': temp_maxs[i] if i < len(temp_maxs) else None,
                    'temp_min_c': temp_mins[i] if i < len(temp_mins) else None,
                    'precipitation_mm': precips[i] if i < len(precips) else None
                })
            print(f"Successfully fetched custom weather schema for location_id: {loc_id}")
        else:
            print(f"Failed for {loc_id} with status code: {response.status_code}")
    except Exception as e:
        print(f"Error fetching {loc_id}: {e}")

weather_df = pd.DataFrame(weather_records)
print(f"\nTotal weather records fetched: {weather_df.shape}")
print(weather_df.head())


weather_output_path = os.path.join(DATA_RAW_DIR, 'weather.csv')
weather_df.to_csv(weather_output_path, index=False)
print(f"Saved weather file successfully | Path: {weather_output_path}")