# 📊 Material Master ALV Report using SAP ABAP

## 📌 Project Overview

This project demonstrates the development of a custom SAP ABAP ALV (ABAP List Viewer) report to display Material Master data in an interactive grid format.

The report fetches data from SAP tables **MARA** (Material Master) and **MAKT** (Material Descriptions) using an **INNER JOIN**, and displays it using the ALV framework.

---

## 🎯 Objective

* To combine material data from multiple SAP tables
* To provide a user-friendly report with filtering and sorting
* To display material details in an interactive ALV grid

---

## 🧠 Key Concepts Used

* ABAP Programming
* Open SQL (INNER JOIN)
* Internal Tables & Structures
* Selection Screen (SELECT-OPTIONS)
* ALV Report (`REUSE_ALV_GRID_DISPLAY`)

---

## 🗂️ Tables Used

| Table | Description                  |
| ----- | ---------------------------- |
| MARA  | Material Master General Data |
| MAKT  | Material Descriptions        |

---

## ⚙️ Features of the Report

* Filter by Material Number and Material Type
* Language-specific descriptions using `sy-langu`
* Interactive ALV Grid
* Sorting and Filtering
* Export to Excel

---

## 🖥️ Screenshots

### 🔹 SE38 Program

![SE38](Screenshots/Screenshot_1_SE38.jpg)

### 🔹 Selection Screen

![Selection Screen](Screenshots/Screenshot_2_Selection.jpg)

### 🔹 ALV Output

![ALV Output](Screenshots/Screenshot_3_ALV_Output.jpg)

### 🔹 Filter Function

![Filter](Screenshots/Screenshot_4_Filter.jpg)

---

## 📁 Project Structure

```
SAP-ALV-Project/
│
├── Z_MARA_MAKT_ALV_REPORT.abap
├── Material_Master_ALV_Report.pdf
├── Screenshots/
│   ├── Screenshot_1_SE38.jpg
│   ├── Screenshot_2_Selection.jpg
│   ├── Screenshot_3_ALV_Output.jpg
│   └── Screenshot_4_Filter.jpg
└── README.md
```

---

## 🚀 How to Run (Conceptual)

1. Open SAP GUI
2. Go to Transaction Code: **SE38**
3. Enter Program Name: `Z_MARA_MAKT_ALV_REPORT`
4. Execute (F8)
5. Apply filters and view ALV output

---

## 📚 Conclusion

This project demonstrates how ABAP can be used to build real-time, interactive reports in SAP using ALV. It provides a practical understanding of data retrieval, processing, and display in SAP systems.

---

## 👨‍💻 Author

**Rohan Soni**
Roll No: 24057109
B.Tech (CSE)
