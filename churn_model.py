import pandas as pd
import numpy as np
from sqlalchemy import create_engine
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, roc_auc_score

# ============================================================================
# 1. DATABASE CONNECTION
# ============================================================================
# Replace 'your_password' with your PostgreSQL password
DB_URI = "postgresql://postgres:YOUR_PASSWORD_HERE@localhost:5432/ecommerce_analytics"
engine = create_engine(DB_URI)

print("[INFO] Loading cleaned sales data from PostgreSQL...")
query = """
SELECT 
    customer_id,
    invoice_no,
    invoice_date,
    line_total,
    quantity
FROM fact_sales_clean
"""
df = pd.read_sql(query, engine)
df['invoice_date'] = pd.to_datetime(df['invoice_date'])

# ============================================================================
# 2. FEATURE ENGINEERING FOR CHURN PREDICTION
# ============================================================================
print("[INFO] Aggregating customer behavioral features...")
snapshot_date = df['invoice_date'].max() + pd.Timedelta(days=1)

features = df.groupby('customer_id').agg({
    'invoice_date': lambda x: (snapshot_date - x.max()).days, # Recency
    'invoice_no': 'nunique',                                   # Frequency
    'line_total': ['sum', 'mean'],                             # Spend Metrics
    'quantity': ['sum', 'mean']                                # Basket Metrics
}).reset_index()

features.columns = [
    'customer_id', 'recency_days', 'order_frequency', 
    'total_monetary', 'avg_order_value', 'total_units', 'avg_units_per_order'
]

# Define Churn: Customer has NOT purchased in the last 90 days
CHURN_THRESHOLD_DAYS = 90
features['is_churned'] = (features['recency_days'] > CHURN_THRESHOLD_DAYS).astype(int)

print(f"Total Unique Customers Analyzed: {len(features)}")
print(f"Churn Distribution:\n{features['is_churned'].value_counts(normalize=True)}")

# ============================================================================
# 3. TRAIN-TEST SPLIT & MODEL TRAINING
# ============================================================================
X = features[[
    'order_frequency', 'total_monetary', 'avg_order_value', 
    'total_units', 'avg_units_per_order'
]]
y = features['is_churned']

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=42, stratify=y
)

print("\n[INFO] Training Random Forest Churn Classifier...")
model = RandomForestClassifier(n_estimators=100, max_depth=6, random_state=42)
model.fit(X_train, y_train)

# ============================================================================
# 4. MODEL EVALUATION
# ============================================================================
y_pred = model.predict(X_test)
y_proba = model.predict_proba(X_test)[:, 1]

print("\n================ MODEL PERFORMANCE REPORT ================")
print(classification_report(y_test, y_pred))
print(f"ROC-AUC Score: {roc_auc_score(y_test, y_proba):.4f}")
print("==========================================================")

# ============================================================================
# 5. EXPORT PREDICTIONS TO POSTGRESQL FOR POWER BI
# ============================================================================
features['churn_probability'] = model.predict_proba(X)[:, 1]
features['risk_category'] = pd.cut(
    features['churn_probability'], 
    bins=[-0.01, 0.35, 0.70, 1.0], 
    labels=['Low Risk', 'Medium Risk', 'High Risk']
)

print("[INFO] Saving predictions back to PostgreSQL database...")
features.to_sql('dim_customer_churn_predictions', engine, if_exists='replace', index=False)
print("[SUCCESS] Table 'dim_customer_churn_predictions' created in PostgreSQL!")