# Explore and Create Reports with Data Studio

## Overview

This lab covers authorizing and launching **Google Data Studio**, connecting a report to the BigQuery `data-to-insights.ecommerce.sales_report` table, formatting fields and custom tables visually, and previewing the interactive report (`ID: GSP409`). Working through the session with student account `student-01-2a9bd4999f1f@qwiklabs.net` and project `qwiklabs-gcp-00-4b1f4330cf1`, the report is renamed **Ecommerce Product Operations Report** with the **Product Inventory Watchlist** heading and custom table (`name`, `productSKU`, `stockLevel`, `ratio`, `restockingLeadTime`, and `total_ordered`), finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Complete Data Studio account onboarding (`Spain`, `Mine`, email preferences set to `No`) and authorize access to BigQuery (`data-to-insights.ecommerce.sales_report`).
- Add a table chart, format `ratio` as a percentage, delete the initial exploratory table, and pass the **Launch Data Studio and create a blank report** check.
- Rename the report to **Ecommerce Product Operations Report**, add a `32px` **Product Inventory Watchlist** title, build a custom table (`name`, `productSKU`, `stockLevel`, `ratio`, `restockingLeadTime`, `total_ordered`) sorted by `ratio` descending with **Wrap text** enabled, and inspect it in **View** mode.

---

## Data Studio Report Architecture

```text
┌───────────────────────────────────────────────────────────┐
│        BigQuery Shared Source: data-to-insights           │
│               ecommerce.sales_report                      │
│  Fields: name, productSKU, ratio, restockingLeadTime,     │
│          stockLevel, total_ordered, sentimentScore/Mag    │
└─────────────────────────────┬─────────────────────────────┘
                              │ Authorized BigQuery Connector
                              ▼
┌───────────────────────────────────────────────────────────┐
│      Data Studio Report: Ecommerce Product Operations     │
│                        Report                             │
│  ├── Heading: Product Inventory Watchlist (32px)          │
│  └── Table (454 rows): name, productSKU, stockLevel,      │
│      ratio (Percent, DESC), restockingLeadTime,           │
│      total_ordered (Wrap text enabled, View mode preview) │
└───────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Lab & Project** | `GSP409`, project `qwiklabs-gcp-00-4b1f4330cf1` | Student account `student-01-2a9bd4999f1f@qwiklabs.net`, completed with **Score: 100 / 100** |
| **Data Source** | `data-to-insights` > `ecommerce` > `sales_report` | Connected via *SHARED PROJECTS* (`454` rows in report table) |
| **Report & Heading** | `Ecommerce Product Operations Report` / `Product Inventory Watchlist` | Heading formatted at `32px` in Arial |
| **Custom Table** | `name`, `productSKU`, `stockLevel`, `ratio`, `restockingLeadTime`, `total_ordered` | `ratio` formatted as `Percent`, sorted `Descending`, `Wrap text` enabled, verified in **View** mode |

---

## Directory Structure

```text
explore_and_create_reports_with_data_studio/
├── screenshots/ # 28 step-by-step execution screenshots (.PNG)
└── README.md    # Lab documentation, architecture diagram, and step-by-step evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Task 1: Launching Data Studio, Connecting `sales_report` & Formatting `ratio`

1. **Lab Initialization (`ID: GSP409`):** Opened **Explore and Create Reports with Data Studio** (`Score: 0 / 100`) with credentials `student-01-2a9bd4999f1f@qwiklabs.net` and project ID `qwiklabs-gcp-00-4b1f4330cf1`.
   ![Lab Overview GSP409](screenshots/01_lab_overview_gsp409_credentials.PNG)

2. **Google Account Welcome Screen:** Selected **I understand** on the student account welcome screen.
   ![Account Welcome Screen](screenshots/02_account_welcome_screen_i_understand.PNG)

3. **Authorizing Data Studio API:** Clicked **CONTINUE** on the **Authorize Data Studio API** prompt.
   ![Authorize Data Studio API](screenshots/03_datastudio_authorize_api_continue.PNG)

4. **Starting Report Creation:** Clicked **Create a report** on the Data Studio home screen.
   ![Data Studio Home Create Report](screenshots/04_datastudio_home_create_report.PNG)

5. **Account Setup Step 1:** Selected **Spain** as Country, entered **Mine** as Company, accepted the terms, and clicked **Continue**.
   ![Setup Step 1 Country And Company](screenshots/05_datastudio_setup_step1_country_company_continue.PNG)

6. **Account Setup Step 2:** Selected **No** for all email update options and clicked **Continue**.
   ![Setup Step 2 Email Preferences](screenshots/06_datastudio_setup_step2_emails_no_continue.PNG)

7. **Creating Report After Setup:** Clicked **Create a report** from the Data Studio home page.
   ![Create Report After Setup](screenshots/07_datastudio_home_create_report_second_time.PNG)

8. **Selecting BigQuery Connector:** On **Connect to data**, selected the **BigQuery** connector card.
   ![Connect To Data BigQuery](screenshots/08_datastudio_add_data_connect_bigquery.PNG)

9. **Authorizing BigQuery Access:** Clicked **AUTHORIZE** under Authorization.
   ![Authorize BigQuery Connector](screenshots/09_datastudio_bigquery_authorize_button.PNG)

10. **Selecting `sales_report` in Shared Projects:** Under **SHARED PROJECTS** (`qwiklabs-gcp-00-4b1f4330cf1`), entered `data-to-insights`, selected dataset `ecommerce` and table `sales_report`, and clicked **Add**.
    ![Select Sales Report Table](screenshots/10_datastudio_shared_projects_sales_report_add.PNG)

11. **Confirming Data Addition:** Clicked **ADD TO REPORT** on the confirmation modal for `sales_report`.
    ![Confirm Add To Report](screenshots/11_datastudio_confirm_add_to_report.PNG)

12. **Opening `Add a chart`:** Clicked **Add a chart** on the report toolbar.
    ![Add A Chart Toolbar](screenshots/12_datastudio_canvas_add_a_chart_button.PNG)

13. **Selecting Table Chart:** Chose the standard **Table** option from the chart menu.
    ![Select Table Chart](screenshots/13_datastudio_add_chart_table_selected.PNG)

14. **Adding `ratio` to Dimension:** Dragged `ratio` into the **Dimension** section alongside `productSKU` (`1 - 100 / 454` rows).
    ![Ratio Added To Dimension](screenshots/14_datastudio_table_dimension_ratio_added.PNG)

15. **Formatting `ratio` as Percent:** Opened `ratio` field settings and changed **Data type** to **Percent** (`5.77%`, `0.33%`, etc.).
    ![Ratio Formatted As Percent](screenshots/15_datastudio_ratio_data_type_percent.PNG)

16. **Deleting Initial Table:** Right-clicked the exploratory table and selected **Delete**.
    ![Delete Initial Table](screenshots/16_datastudio_table_context_menu_delete.PNG)

17. **Task 1 Checkpoint Verified:** Completed **Launch Data Studio and create a blank report** (*Assessment Completed!*).
    ![Task 1 Blank Report Verified](screenshots/17_task1_launch_datastudio_blank_report_verified.PNG)

---

### Task 2: Customizing the Report, Table & View Preview

18. **Canvas Ready for Customization:** Confirmed the blank report canvas (`Untitled Report`) after deleting the initial table.
    ![Blank Canvas Ready](screenshots/18_datastudio_untitled_report_resaltado.PNG)

19. **Renaming Report & Selecting Text Tool:** Renamed the report to **Ecommerce Product Operations Report** and selected the text box tool (`A`).
    ![Renamed Report And Text Tool](screenshots/19_datastudio_renamed_report_text_tool.PNG)

20. **Adding Heading (`32px`):** Entered **Product Inventory Watchlist** on the canvas and set the font size to `32` in **Text properties**.
    ![Product Inventory Watchlist Heading 32px](screenshots/20_datastudio_title_product_inventory_watchlist_32px.PNG)

21. **Inserting Table via Menu:** Opened **Insert** and selected **Table**.
    ![Insert Table Menu](screenshots/21_datastudio_insert_menu_table_selected.PNG)

22. **Configuring Dimensions & Metrics:** Set **Dimension** to `productSKU` and **Metric** to `stockLevel`, `ratio`, and `restockingLeadTime` in **Setup**.
    ![Table Dimensions And Metrics](screenshots/22_datastudio_table_dimensions_metrics_configured.PNG)

23. **Sorting by `ratio` Descending:** Configured **Sort #1** to `ratio` in **Descending** order.
    ![Sort By Ratio Descending](screenshots/23_datastudio_table_sort_ratio_descending.PNG)

24. **Enabling `Wrap text` in Style:** Switched to the **Style** tab and enabled **Wrap text**.
    ![Style Wrap Text Enabled](screenshots/24_datastudio_table_style_wrap_text_enabled.PNG)

25. **Adding `name` and `total_ordered`:** Added `name` above `productSKU` under **Dimension** and `total_ordered` under **Metric** in **Setup**.
    ![Added Name And Total Ordered](screenshots/25_datastudio_table_name_and_total_ordered_added.PNG)

26. **Adjusting Column Widths Before View:** Adjusted column widths across `name`, `productSKU`, `stockLevel`, `ratio`, `restockingLeadTime`, and `total_ordered` and highlighted **View**.
    ![Columns Resized And View Button](screenshots/26_datastudio_columns_resized_view_button.PNG)

27. **Previewing Report in `View` Mode:** Switched to **View** mode and verified the **Product Inventory Watchlist** report and table (`1 - 100 / 454`).
    ![Report Preview In View Mode](screenshots/27_datastudio_view_mode_preview_verified.PNG)

28. **Lab Completed (`Score: 100 / 100`):** Finished **Explore and Create Reports with Data Studio** (`ID: GSP409`) with **Score: 100 / 100**.
    ![Lab GSP409 Completed Score 100](screenshots/28_lab_gsp409_completed_score_100_end.PNG)
