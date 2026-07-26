import pandas as pd
import mysql.connector

# -------------------------------
# Read CSV
# -------------------------------
csv_path = r"C:\Users\adity\Desktop\Swiggy sales\SQL - Swiggy Analysis\Swiggy_Data.csv"

df = pd.read_csv(csv_path)
print("Rows before:", len(df))

df = df.drop_duplicates()

print("Rows after:", len(df))

# Rename columns
df.columns = [
    "State",
    "City",
    "Order_Date",
    "Restaurant_Name",
    "Location",
    "Category",
    "Dish_Name",
    "Price_INR",
    "Rating",
    "Rating_Count"
]
# Convert date format
df["Order_Date"] = pd.to_datetime(
    df["Order_Date"],
    format="%d-%m-%Y"
).dt.strftime("%Y-%m-%d")
# -------------------------------
# Connect MySQL
# -------------------------------
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="adi7789",
    database="swiggy"
)

cursor = conn.cursor()

# Drop old table
cursor.execute("DROP TABLE IF EXISTS swiggy_data")

# Create table
cursor.execute("""
CREATE TABLE swiggy_data(
State VARCHAR(100),
City VARCHAR(100),
Order_Date DATE,
Restaurant_Name VARCHAR(255),
Location VARCHAR(255),
Category VARCHAR(255),
Dish_Name VARCHAR(255),
Price_INR FLOAT,
Rating FLOAT,
Rating_Count INT
)
""")

# Convert NaN to None
df = df.where(pd.notnull(df), None)

# Insert query
sql = """
INSERT INTO swiggy_data
(State, City, Order_Date, Restaurant_Name, Location,
Category, Dish_Name, Price_INR, Rating, Rating_Count)
VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
"""

# Insert in batches
batch_size = 5000

for start in range(0, len(df), batch_size):

    end = start + batch_size

    batch = df.iloc[start:end]

    cursor.executemany(sql, batch.values.tolist())

    conn.commit()

    print(f"Imported {min(end, len(df))}/{len(df)} rows")

cursor.close()
conn.close()

print("\n✅ Import Completed Successfully!")
