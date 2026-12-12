# Loads data/processed/telco_churn_clean.csv into the telco_churn table in MySQL.
# Run 01_create_table.sql first, then run this from the project root:
#   python sql/load_data.py

import pandas as pd
from sqlalchemy import create_engine

# Connection details - change these to match your MySQL setup
db_user = 'root'
db_password = 'your_password'
db_host = 'localhost'
db_port = '3306'
db_name = 'churn_db'

engine = create_engine('mysql+pymysql://' + db_user + ':' + db_password + '@' + db_host + ':' + db_port + '/' + db_name)

df = pd.read_csv('data/processed/telco_churn_clean.csv')

# Rename columns to match the table (lowercase, snake_case)
df.columns = [
    'customer_id', 'gender', 'senior_citizen', 'partner', 'dependents', 'tenure',
    'phone_service', 'multiple_lines', 'internet_service', 'online_security',
    'online_backup', 'device_protection', 'tech_support', 'streaming_tv',
    'streaming_movies', 'contract', 'paperless_billing', 'payment_method',
    'monthly_charges', 'total_charges', 'churn', 'tenure_group', 'churn_flag'
]

df.to_sql('telco_churn', engine, if_exists='append', index=False)

print('Loaded', len(df), 'rows into telco_churn')
