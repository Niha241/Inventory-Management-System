# 📦 Asset Management System

A database-based Asset Management System developed to manage hardware assets, locations, vendors, and maintenance records efficiently.

---

## 📌 Project Overview

The Asset Management System helps organizations digitally manage their hardware devices and related information.

The system stores asset details, tracks asset locations, maintains vendor information, and manages maintenance records.

---

## ✨ Features

* ✅ Manage hardware assets/devices
* ✅ Store asset details
* ✅ Track asset locations
* ✅ Manage vendor information
* ✅ Maintain asset warranty details
* ✅ Store purchase information
* ✅ Manage maintenance/ticket records

---

## 🛠 Technologies Used

### Backend

* Node.js

### Database

* Oracle Database

### Tools

* SQL
* VS Code

---

## 🗄 Database Tables

### 1. Assets Table

Stores hardware/device information:

* Asset ID
* Asset Tag
* Category
* Sub Category
* Manufacturer
* Model Number
* Serial Number
* Status
* Purchase Date
* Warranty Expiry
* Purchase Cost
* Location ID

---

### 2. Locations Table

Stores asset location details:

* Location ID
* Building Name
* Floor
* Room Number
* Site Manager

---

### 3. Vendors Table

Stores vendor details:

* Vendor ID
* Company Name
* Contact Name
* Contact Email
* Contact Phone
* Support Portal

---

### 4. Maintenance/Ticket Table

Stores maintenance information:

* Ticket ID
* Asset ID
* Ticket Type
* Issue Description
* Opened Date
* Resolved Date
* Cost

---

## 📂 Project Structure

```
Asset-Management-System

│
├── backend
│   └── server.js
│
├── database
│   ├── create_tables.sql
│   └── insert_data.sql
│
├── screenshots
│
└── README.md
```

---




