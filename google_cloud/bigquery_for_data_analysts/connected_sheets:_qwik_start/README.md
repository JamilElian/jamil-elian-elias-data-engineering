# Connected Sheets: Qwik Start

## Overview

This lab demonstrates how to analyze a large BigQuery public dataset (`bigquery-public-data.chicago_taxi_trips.taxi_trips`, `212M Rows`) directly inside Google Sheets using Connected Sheets (`ID: GSP870`, project `qwiklabs-gcp-01-3bcf60718993`). It covers connecting BigQuery to Google Sheets, running formulas, building pie and line charts with filters, creating and formatting pivot tables, extracting a subset of rows, defining calculated columns, and configuring manual and scheduled refreshes.

---

## Lab Objectives

- Connect Google Sheets to `bigquery-public-data.chicago_taxi_trips.taxi_trips` under project `qwiklabs-gcp-01-3bcf60718993`.
- Calculate unique taxi companies (`=COUNTUNIQUE(taxi_trips!company)` -> `170` in this run), tipped trips (`=COUNTIF(taxi_trips!tips,">0")` -> `80888349`), fare trips (`=COUNTIF(taxi_trips!fare,">0")` -> `211973258`), and tip ratio (`=D1/E1` -> `0.3815969513`, ~`38.2%`).
- Build pie charts of `fare` (`Sum` and `Count`) grouped by `payment_type` and a monthly line chart of `fare` filtered to mobile payments (`Text contains "mobile"`).
- Create a pivot table of `trip_start_timestamp` by `Hour` (`Rows`) and `Day of the week` (`Columns`) for `fare` (`COUNTA` with number formatting and conditional color scale `B3:H26`, then `AVERAGE`).
- Extract `25,000` rows of `trip_start_timestamp`, `fare`, `tips`, and `tolls` ordered by `trip_start_timestamp DESC`.
- Add calculated column `tip_percentage` using `=IF(fare>0,tips/fare*100,0)` and configure **Refresh options** / **Scheduled refresh** (`1` hour).

---

## Connected Sheets Workflow Architecture

```text
┌───────────────────────────────────────────────────────────┐
│  BigQuery Public Data: chicago_taxi_trips.taxi_trips      │
│  Project: qwiklabs-gcp-01-3bcf60718993 (212M Rows)        │
└─────────────────────────────┬─────────────────────────────┘
                              │ Data > Data Connectors > Connect to BigQuery
                              ▼
┌───────────────────────────────────────────────────────────┐
│  Google Sheets Connected Data Source (`taxi_trips`)       │
│  • Formulas (COUNTUNIQUE, COUNTIF, ratio)                 │
│  • Charts (Pie: fare Sum/Count; Line: Year-Month mobile)  │
│  • Pivot Table (Hour x Day of week, COUNTA/AVERAGE)       │
│  • Extract (25,000 rows, DESC timestamp)                  │
│  • Calculated Column (`tip_percentage`)                   │
└─────────────────────────────┬─────────────────────────────┘
                              │ Refresh options / Scheduled refresh (1 hr)
                              ▼
┌───────────────────────────────────────────────────────────┐
│  Up-to-Date Analyses & Refreshed Sheets Views             │
└───────────────────────────────────────────────────────────┘
```

### Lab Summary & Key Findings

| Area | Identifier / Details | Key Outcome / Findings |
| :--- | :--- | :--- |
| **Lab & Project** | `GSP870`, project `qwiklabs-gcp-01-3bcf60718993` | Authenticated as `student-01-436a56d20ef5@qwiklabs.net`; finished with `Score: 100 / 100` |
| **Formulas** | `COUNTUNIQUE`, `COUNTIF`, `=D1/E1` | `170` companies, `80,888,349` tipped trips, `211,973,258` fare trips, `~38.16%` (`0.3815969513`) ratio |
| **Charts & Pivots** | `payment_type`, `Year-Month`, `Hour` x `Day of week` | Cash leads count (`58.0%`) and fare sum (`49.3%`); mobile line chart spans `2017–2023`; pivot uses color scale on `B3:H26` and `COUNTA`/`AVERAGE` of `fare` |
| **Extract & Refresh** | `25,000` rows, `tip_percentage`, `1` hour schedule | Extracted `trip_start_timestamp`, `fare`, `tips`, `tolls` (`DESC`); added `tip_percentage`; configured `Refresh all` and `Scheduled refresh` (`1` hour) |

---

## Directory Structure

```text
connected_sheets_qwik_start/
├── screenshots/                        # 59 step-by-step execution screenshots (.PNG)
├── src/
│   └── connected_sheets_formulas.txt   # Formulas and calculated column expressions used in the lab
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code / Expressions (`src/`)

### `src/connected_sheets_formulas.txt`

```text
# Task 3: Connected Sheets Formulas on bigquery-public-data.chicago_taxi_trips.taxi_trips

# Unique taxi companies (Cell A1):
=COUNTUNIQUE(taxi_trips!company)

# Trips with tips > 0 (Cell D1):
=COUNTIF(taxi_trips!tips,">0")

# Trips with fare > 0 (Cell E1):
=COUNTIF(taxi_trips!fare,">0")

# Share of trips with a tip (Cell F1):
=D1/E1

# Task 7: Calculated column `tip_percentage`:
=IF(fare>0,tips/fare*100,0)
```

---

## Step-by-Step Execution & Verification Evidence

### Task 1 & Task 2: Opening Google Sheets and Connecting to `taxi_trips`

1. **Lab Overview & Credentials (`ID: GSP870`):** Opened **Connected Sheets: Qwik Start** (`Score: 0 / 100`) and viewed the **Lab setup and access** panel (`student-01-436a56d20ef5@qwikl...`, project `qwiklabs-gcp-01-3bcf60718993`).
   ![Lab Overview GSP870](screenshots/01_lab_overview_gsp870_credentials.PNG)

2. **Google Sign-In Email:** Entered `student-01-436a56d20ef5@qwiklabs.net` and highlighted **Next**.
   ![Sheets Sign In Email](screenshots/02_sheets_signin_email_next.PNG)

3. **Google Sign-In Password:** Entered the student account password and highlighted **Next**.
   ![Sheets Sign In Password](screenshots/03_sheets_signin_password_next.PNG)

4. **Account Welcome Screen:** Clicked **I understand** on the new account notice.
   ![Account Welcome Screen](screenshots/04_account_welcome_screen_i_understand.PNG)

5. **Google Sheets Home:** Highlighted **Blank spreadsheet** under **Start a new spreadsheet**.
   ![Sheets Home Blank Spreadsheet](screenshots/05_sheets_home_blank_spreadsheet.PNG)

6. **Blank Spreadsheet Menu:** Opened the blank spreadsheet with **Data** highlighted.
   ![Sheets Blank Data Menu](screenshots/06_sheets_blank_menu_data_resaltado.PNG)

7. **Connect Modal:** Clicked **Get connected** on the **Connect and analyze big data in Sheets** dialog.
   ![Connect Modal Get Connected](screenshots/07_sheets_connect_modal_get_connected.PNG)

8. **Choosing Cloud Project:** Highlighted project `qwiklabs-gcp-01-3bcf607...` in **Add data connection**.
   ![Select Cloud Project](screenshots/08_sheets_add_data_connection_select_project.PNG)

9. **Choosing Dataset Group:** Highlighted **Public datasets** (`bigquery-public-data`) under `qwiklabs-gcp-01-3bcf60718993`.
   ![Choose Dataset Public Datasets](screenshots/09_sheets_choose_dataset_public_datasets.PNG)

10. **Selecting `chicago_taxi_trips`:** Highlighted `chicago_taxi_trips` inside `bigquery-public-data`.
    ![Select Chicago Taxi Trips](screenshots/10_sheets_bigquery_public_data_chicago_taxi_trips.PNG)

11. **Connecting `taxi_trips`:** Highlighted `taxi_trips` and **Connect** to establish the data connection.
    ![Connect Taxi Trips](screenshots/11_sheets_select_table_taxi_trips_connect.PNG)

---

### Task 3: Formulas in Connected Sheets

12. **Opening Function Menu:** In the connected `taxi_trips` sheet (`212M Rows`), opened **Function** and highlighted **COUNTUNIQUE**.
    ![Function Countunique](screenshots/12_sheets_connected_taxi_trips_function_countunique.PNG)

13. **Inserting Formula into New Sheet:** Selected **New sheet** and highlighted **Create** in **Insert Formula**.
    ![Insert Formula New Sheet](screenshots/13_sheets_insert_formula_new_sheet_create.PNG)

14. **Applying `=COUNTUNIQUE(taxi_trips!company)`:** Entered `=COUNTUNIQUE(taxi_trips!company)` in `A1` and highlighted **Apply**.
    ![Formula Countunique Company](screenshots/14_sheets_formula_countunique_company_apply.PNG)

15. **Unique Companies Result:** Confirmed `170` in cell `A1`.
    ![Countunique Company Result 170](screenshots/15_sheets_countunique_company_result_170.PNG)

16. **Applying `=COUNTIF(taxi_trips!tips,">0")`:** Entered `=COUNTIF(taxi_trips!tips,">0")` in `D1` and highlighted **Apply**.
    ![Formula Countif Tips](screenshots/16_sheets_formula_countif_tips_gt0_apply.PNG)

17. **Tipped Trips Result:** Confirmed `80888349` in cell `D1`.
    ![Countif Tips Result](screenshots/17_sheets_countif_tips_gt0_result_80888349.PNG)

18. **Fare Trips Result (`>0`):** Confirmed `211973258` in cell `E1` for `=COUNTIF(taxi_trips!fare,">0")`.
    ![Countif Fare Result](screenshots/18_sheets_countif_fare_gt0_result_211973258.PNG)

19. **Task 3 Verified:** Completed **Use Formulas in Connected sheet** (*Assessment Completed!*).
    ![Task 3 Formulas Verified](screenshots/19_task3_use_formulas_connected_sheet_verified.PNG)

20. **Tipped Trip Share (`=D1/E1`):** Calculated `0.3815969513` in cell `F1`.
    ![Formula Tip Ratio Result](screenshots/20_sheets_formula_tip_ratio_d1_e1_result.PNG)

---

### Task 4: Charts (Payment Types & Mobile Trends)

21. **Creating Pie Chart on New Sheet:** Clicked **Chart** from `taxi_trips`, kept **New sheet**, and highlighted **Create**.
    ![Create Chart New Sheet](screenshots/21_sheets_create_chart_new_sheet_create.PNG)

22. **Pie Chart Setup (`fare` Sum):** Selected **Pie chart**, set `payment_type` as **Label**, `fare` (*Sum*) as **Value**, and highlighted **Apply**.
    ![Pie Chart Editor Fare Sum](screenshots/22_sheets_chart_editor_pie_payment_type_fare_sum.PNG)

23. **Pie Chart (`fare` Sum):** Generated the pie chart showing *Cash* (`49.3%`), *Credit Card* (`47.2%`), *Mobile* (`1.2%`), and *Prcard* (`1.1%`).
    ![Pie Chart Fare Sum](screenshots/23_sheets_pie_chart_fare_sum_by_payment_type.PNG)

24. **Changing Pie Value to `Count`:** Updated `fare` under **Value** from *Sum* to *Count* and highlighted **Apply**.
    ![Pie Chart Editor Fare Count](screenshots/24_sheets_chart_editor_pie_fare_count_apply.PNG)

25. **Pie Chart (`fare` Count):** Generated the count pie chart showing *Cash* (`58.0%`), *Credit Card* (`39.3%`), *Mobile* (`1.0%`), and *Unknown* (`0.5%`).
    ![Pie Chart Fare Count](screenshots/25_sheets_pie_chart_fare_count_by_payment_type.PNG)

26. **Creating Line Chart on New Sheet:** Opened **Create chart** from `taxi_trips` with **New sheet** selected and **Create** highlighted.
    ![Create Line Chart](screenshots/26_sheets_create_line_chart_new_sheet_create.PNG)

27. **Line Chart Setup (`Year-Month`):** Selected **Line chart**, `trip_start_timestamp` grouped by **Year-Month** on **X-axis**, `fare` in **Series**, and **Apply** highlighted.
    ![Line Chart Editor Year Month](screenshots/27_sheets_chart_editor_line_year_month_fare.PNG)

28. **Monthly `fare` Line Chart:** Displayed the line chart of `fare` over time (`1/1/2014` to `1/1/2022`).
    ![Line Chart Fare Over Time](screenshots/28_sheets_line_chart_fare_over_time_year_month.PNG)

29. **Adding `payment_type` Filter:** Added `payment_type` under **Filter** with **Showing all items** highlighted.
    ![Chart Filter Payment Type](screenshots/29_sheets_chart_editor_filter_payment_type.PNG)

30. **Filtering `Text contains` `mobile`:** Set **Filter by condition** to **Text contains** with value `mobile` and **OK** highlighted.
    ![Chart Filter Text Contains Mobile](screenshots/30_sheets_chart_filter_condition_text_contains_mobile.PNG)

31. **Applying Mobile Filter:** Confirmed `Text contains "mobile"` under `payment_type` and highlighted **Apply**.
    ![Chart Filter Mobile Active](screenshots/31_sheets_chart_editor_filter_mobile_active_apply.PNG)

32. **Mobile `fare` Trend (`2017–2023`):** Viewed the filtered monthly line chart for mobile payments.
    ![Line Chart Mobile Filtered](screenshots/32_sheets_line_chart_fare_filtered_mobile_2017_2023.PNG)

33. **Task 4 Verified:** Completed **Use Charts** (*Assessment Completed!*).
    ![Task 4 Charts Verified](screenshots/33_task4_use_charts_verified.PNG)

---

### Task 5: Pivot Tables (Ride Volume & Average Fare)

34. **Creating Pivot Table on New Sheet:** Clicked **Pivot table** from `taxi_trips`, kept **New sheet**, and highlighted **Create**.
    ![Create Pivot Table](screenshots/34_sheets_create_pivot_table_new_sheet_create.PNG)

35. **Pivot Setup (`Hour` & `COUNTA` of `fare`):** Added `trip_start_timestamp` (`Hour`) to **Rows**, `fare` (`COUNTA`) to **Values**, and highlighted **Apply**.
    ![Pivot Editor Hour Counta](screenshots/35_sheets_pivot_editor_rows_hour_values_counta_fare.PNG)

36. **Hourly Ride Count Pivot:** Viewed `COUNTA of fare` across hours `0` to `23`.
    ![Pivot Table Counta By Hour](screenshots/36_sheets_pivot_table_counta_fare_by_hour.PNG)

37. **Adding `Day of the week` Columns:** Added `trip_start_timestamp` (`Day of the week`) to **Columns** and highlighted **Apply**.
    ![Pivot Editor Day Of Week](screenshots/37_sheets_pivot_editor_columns_day_of_week_apply.PNG)

38. **Hour x Day of Week Matrix:** Viewed the matrix across *Sunday* to *Saturday* with **Format** highlighted.
    ![Pivot Table Hour By Day](screenshots/38_sheets_pivot_table_hour_by_day_of_week_format_menu.PNG)

39. **Number Formatting & Decimal Reduction:** Formatted values and highlighted **Decrease decimal places**.
    ![Pivot Table Decrease Decimal](screenshots/39_sheets_pivot_table_formatted_thousands_decrease_decimal.PNG)

40. **Formatted Integer Matrix:** Confirmed clean integer formatting (`1,979,979` at hour `0`, Sunday) with **Format** highlighted.
    ![Pivot Table Formatted Integers](screenshots/40_sheets_pivot_table_formatted_integers_format_menu.PNG)

41. **Applying Conditional Color Scale:** Configured **Color scale** on `B3:H26` (`Min value` to `Max value`) and highlighted **Done**.
    ![Conditional Color Scale Done](screenshots/41_sheets_conditional_formatting_color_scale_done.PNG)

42. **Color Scale Applied:** Verified the color scale across `B3:H26` in the pivot table.
    ![Pivot Table Color Scale Applied](screenshots/42_sheets_pivot_table_color_scale_applied.PNG)

43. **Switching Values to `AVERAGE` of `fare`:** Changed `fare` under **Values** to **AVERAGE** and highlighted **Apply**.
    ![Pivot Editor Average Fare](screenshots/43_sheets_pivot_editor_values_average_fare_apply.PNG)

44. **Task 5 Verified:** Completed **Use Pivot tables** (*Assessment Completed!*).
    ![Task 5 Pivot Tables Verified](screenshots/44_task5_use_pivot_tables_verified.PNG)

---

### Task 6, Task 7 & Task 8: Extract, Calculated Column & Refresh

45. **Creating Extract on New Sheet:** Clicked **Extract** from `taxi_trips`, kept **New sheet**, and highlighted **Create**.
    ![Create Extract New Sheet](screenshots/45_sheets_create_extract_new_sheet_create.PNG)

46. **Extract Editor (`25,000` Row Limit):** Opened **Extract editor** showing default columns, `25,000` row limit, and **Edit** highlighted.
    ![Extract Editor Columns Edit](screenshots/46_sheets_extract_editor_columns_edit_25000_rows.PNG)

47. **Selecting Extract Columns:** Checked `trip_start_timestamp`, `fare`, `tips`, and `tolls` under individual column selection.
    ![Extract Select Columns](screenshots/47_sheets_extract_select_columns_timestamp_fare_tips_tolls.PNG)

48. **Adding Sort Rule:** Highlighted **Add** under **Sort** with the four columns selected.
    ![Extract Editor Sort Add](screenshots/48_sheets_extract_editor_sort_add.PNG)

49. **Sorting Descending by `trip_start_timestamp`:** Set sort to `trip_start_timestamp` (*Desc*), kept `25,000` rows, and highlighted **Apply**.
    ![Extract Editor Sort Desc Apply](screenshots/49_sheets_extract_editor_sort_timestamp_desc_apply.PNG)

50. **Extracted Rows (`12/31/2023`):** Viewed extracted records starting from `12/31/2023`.
    ![Extract Rows 12 31 2023](screenshots/50_sheets_extract_rows_12_31_2023_flecha_abajo.PNG)

51. **Task 6 Verified:** Completed **Using Extract** (*Assessment Completed!*).
    ![Task 6 Using Extract Verified](screenshots/51_task6_using_extract_verified.PNG)

52. **Opening Calculated Column Dialog:** Highlighted **+ Calculated column** in the `taxi_trips` toolbar.
    ![Calculated Column Button](screenshots/52_sheets_taxi_trips_calculated_column_button.PNG)

53. **Adding `tip_percentage` Column:** Entered `tip_percentage`, formula `=IF(fare>0,tips/fare*100,0)`, and highlighted **Add**.
    ![Add Calculated Column Tip Percentage](screenshots/53_sheets_add_calculated_column_tip_percentage.PNG)

54. **Applying `tip_percentage`:** Confirmed `tip_percentage` in the sheet preview and highlighted **Apply**.
    ![Calculated Column Tip Percentage Apply](screenshots/54_sheets_calculated_column_tip_percentage_apply.PNG)

55. **Inspecting `tip_percentage` Values:** Viewed calculated percentage values (`20`, `24.8447205`, etc.) in the `tip_percentage` column.
    ![Calculated Column Tip Percentage Values](screenshots/55_sheets_calculated_column_tip_percentage_values.PNG)

56. **Task 7 Verified:** Completed **Calculated columns** (*Assessment Completed!*).
    ![Task 7 Calculated Columns Verified](screenshots/56_task7_calculated_columns_verified.PNG)

57. **Refresh Options & `Refresh all`:** Highlighted **Refresh options** and **Refresh all** in the sidebar.
    ![Refresh Options Refresh All](screenshots/57_sheets_refresh_options_panel_refresh_all.PNG)

58. **Configuring Scheduled Refresh:** Set **Scheduled refresh** to repeat every `1` `hours` (`Dec 10, 2026`, `7:00 PM - 8:00 PM`) and highlighted **Save**.
    ![Scheduled Refresh Every 1 Hour](screenshots/58_sheets_scheduled_refresh_every_1_hour_save.PNG)

59. **Lab Completed (`100 / 100`):** Finished **Connected Sheets: Qwik Start** (`ID: GSP870`) with `Score: 100 / 100` and **End** highlighted.
    ![Lab Completed Score 100](screenshots/59_lab_completed_gsp870_score_100_end.PNG)
