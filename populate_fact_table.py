import mysql.connector

conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="adi7789",
    database="swiggy"
)

cursor = conn.cursor()

# Clear existing data (optional)
cursor.execute("DELETE FROM fact_swiggy_orders")
conn.commit()

batch_size = 5000
offset = 0

while True:

    query = f"""
    INSERT INTO fact_swiggy_orders
    (
        date_id,
        Price_INR,
        Rating,
        Rating_Count,
        location_id,
        restaurant_id,
        category_id,
        dish_id
    )

    SELECT
        dd.date_id,
        s.Price_INR,
        s.Rating,
        s.Rating_Count,
        dl.location_id,
        dr.restaurant_id,
        dc.category_id,
        dsh.dish_id

    FROM swiggy_data s

    JOIN dim_date dd
        ON dd.Full_Date = s.Order_Date

    JOIN dim_location dl
        ON dl.State = s.State
       AND dl.City = s.City
       AND dl.Location = s.Location

    JOIN dim_restaurant dr
        ON dr.Restaurant_Name = s.Restaurant_Name

    JOIN dim_category dc
        ON dc.Category = s.Category

    JOIN dim_dish dsh
        ON dsh.Dish_Name = s.Dish_Name

    LIMIT {batch_size} OFFSET {offset};
    """

    cursor.execute(query)
    conn.commit()

    inserted = cursor.rowcount

    if inserted == 0:
        break

    offset += batch_size

    print(f"Inserted {offset} rows...")

print("✅ Fact table populated successfully!")

cursor.close()
conn.close()