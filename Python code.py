import pandas as pd
import numpy as np

try:
    df = pd.read_csv(r"C:\Users\ashwi\Downloads\CNA project\data set\Dataset.csv")
    print("Step 1: File loaded successfully!")
except FileNotFoundError:
    print(r"Error: 'C:\Users\ashwi\Downloads\CNA project\data set\Dataset.csv' not found.")

def process_customer_data(input_df):
    # We create a copy so we don't mess up the original data
    df = input_df.copy()
  
    binary_cols = ['Discount Applied', 'Promo Code Used', 'Subscription Status']
    for col in binary_cols:
        if col in df.columns:
            df[col] = df[col].map({'Yes': 1, 'No': 0, 'y': 1, 'n': 0}).fillna(0)
    
    if 'Size' in df.columns:
        df['Size'] = df['Size'].str.upper()
    if 'Gender' in df.columns:
        df['Gender'] = df['Gender'].str.title()
    
    
    if 'Review Rating' in df.columns:
        df['Review Rating'] = df['Review Rating'].fillna(df['Review Rating'].median())

    
    
    
    df['Dependency Score'] = (df['Discount Applied'] + df['Promo Code Used']) / 2

   
    df['Total_Estimate_Value'] = df['Purchase Amount (USD)'] * (df['Previous Purchases'] + 1)
    
   
    df['Value Tier'] = pd.qcut(
        df['Total_Estimate_Value'], 
        q=3, 
        labels=['Tier 3 (Budget)', 'Tier 2 (Regular)', 'Tier 1 (VIP)'],
        duplicates='drop'
    )

   
    df['Satisfaction Flag'] = np.where(
        (df['Review Rating'] >= 4.0) & (df['Previous Purchases'] > 5), 
        'Loyal Advocate', 
        np.where(df['Review Rating'] <= 2.5, 'At Risk', 'Standard')
    )

    return df

processed_df = process_customer_data(df)

processed_df.to_csv(r"C:\Users\ashwi\Downloads\CNA project\data set\cleaned_customer_data.csv", index=False)


print("\n--- Process Complete! New Columns Created ---")
print(processed_df[['Customer ID', 'Value Tier', 'Dependency Score', 'Satisfaction Flag']].head())
print("\nFinal file saved as: 'cleaned_customer_data.csv'")