#!/usr/bin/env python
# coding: utf-8

# In[1]:


import pandas as pd
import numpy as np


# In[2]:


# Read the CSV
df=pd.read_csv(r"D:\data analysis\We Analyzed Grocery Store Data \grocery_transactions_dz_clean.csv"
)


# In[3]:


print(df.shape)


# In[5]:


# Check the current data type
print(df["purchase_datetime"].dtype)

# Convert the column to datetime
df["purchase_datetime"] = pd.to_datetime(
    df["purchase_datetime"],
    format="%m/%d/%Y %H:%M",
    errors="coerce"
)


# In[6]:


# Check the result
print(df["purchase_datetime"].dtype)
print(df["purchase_datetime"].head())


# In[7]:


df["purchase_datetime"] = df["purchase_datetime"].dt.strftime(
    "%Y-%m-%d %H:%M:%S"
)


# In[8]:


# Convert purchase_date to datetime
df["purchase_date"] = pd.to_datetime(
    df["purchase_date"],
    format="%m/%d/%Y",
    errors="coerce"
)

# Check the result
print(df["purchase_date"].dtype)
print(df["purchase_date"].head())


# In[9]:


df["purchase_date"] = df["purchase_date"].dt.strftime(
    "%Y-%m-%d"
)


# In[11]:


import os

# --- 8. Save cleaned file (UTF-8, so French accents are preserved correctly) ---
output_dir = r"D:\data analysis\We Analyzed Grocery Store Data \files"
os.makedirs(output_dir, exist_ok=True)  # create the folder if it doesn't exist yet

output_path = os.path.join(output_dir, "grocery_transactions_dz_clean.csv")

df.to_csv(output_path, index=False, encoding="utf-8-sig")
print(f"Saved cleaned file to: {output_path}")


# In[16]:


print(df.isna().sum())


# In[17]:


print(df[['quantity', 'unit_price']].describe().round(2))


# In[18]:


# Product popularity
print(df['product_name'].value_counts().head(10))


# In[19]:


# Register usage
print(df['register'].value_counts().sort_index())


# In[20]:


# Uniques
print(f"Transactions: {df['transaction_id'].nunique()}")
print(f"Products:     {df['product_name'].nunique()}")
print(f"UPCs:         {df['upc'].nunique()}")


# In[21]:


print(df['product_name'].value_counts().head(15))


# In[22]:


# Check for duplicate line items — same transaction + same line number shouldn't repeat


# In[ ]:




