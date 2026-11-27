# Mobile Pathology Lab Management Module

> **Mobile Developer Interview Round Assignment**  
> Technology Stack: **Flutter & Dart (Web Application)**  
> Architecture: **Service-Repository Pattern with Reactive State Management (`ChangeNotifier`)**

---

## 1. Overview & Objective

This application is a clean, optimized, and beginner-friendly **Pathology Mini-Module** built with **Flutter Web** and **Dart**. It fulfills all the requirements specified in the company assignment document while maintaining an easy-to-explain codebase suitable for a mobile developer interview.

### Core Features Implemented:
1. **Screen 1: Test Master (Create / List / Search)**
   - Add new pathology tests with Name, Code, Sample Type, Normal Range (string), and Price.
   - List registered tests with clean card views and sample/price details.
   - Real-time search filter by test name.
2. **Screen 2: Test Order / Lab Request (Create / List for Today)**
   - Create lab test requests with Patient Name, Indian Mobile Number (10 digits with default `+91` country code), Dropdown selection of tests from Test Master, and Order Date.
   - Built-in Indian phone validation: enforces exactly 10 digits, digits-only input formatter, starts with 6, 7, 8, or 9, and automatically stores as `+91 <number>`.
   - Automatic generation of unique sequential order numbers (`ORD-1001`, `ORD-1002`, etc.).
   - List today's orders (with filter toggle for today vs all).
3. **Screen 3: Result Entry & Lab Reports (Enter / Complete / View)**
   - Select an order to enter lab test result value and technician notes.
   - Mark order status as **Completed**.
   - View completed results and open a clean **Pathology Test Report Dialog** (ready for viewing/printing).

---

## 2. Setup & Execution Instructions

### Prerequisites:
- **Flutter SDK** (v3.19 or higher, installed with Dart)
- **Google Chrome** browser (for running Flutter Web)

### Step 1: Clone / Navigate to Project Directory
```bash
cd /Users/ahmedabbas/Mobile_Pathology
```

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Run the Web Application
To run the web app in Chrome with live reload:
```bash
flutter run -d chrome
```

### Step 4: Run Tests & Static Analysis
```bash
flutter analyze
flutter test
```

### Step 5: (Optional) Build Production Web Release
```bash
flutter build web
```
The compiled production web assets are placed in `build/web/`.

---

## 3. Project Directory Structure

```text
lib/
├── main.dart                   # Application entry point, medical theme & navigation
├── models/
│   ├── test_model.dart         # PathologyTest model (name, code, sampleType, normalRange, price)
│   └── order_model.dart        # TestOrder model (orderNumber, patient, test, date, results, status)
├── services/
│   └── pathology_service.dart  # Central business logic, in-memory store & reactive state
└── screens/
    ├── test_master_screen.dart # Screen 1: Test Master setup, listing & live search
    ├── test_order_screen.dart  # Screen 2: Test order creation & listing today's orders
    └── result_entry_screen.dart# Screen 3: Result value entry, mark completed & view report
```

---

## 4. How to Explain the Code in Assessment (Interview Guide)

### A. Architectural Pattern: Service + Reactive State
- **Why this pattern?**  
  It separates the **Data/Business Logic** (`PathologyService`) from the **User Interface** (`Screens`), adhering to clean architecture principles without introducing complex dependencies like Bloc or Riverpod.
- **How does UI update?**  
  `PathologyService` extends `ChangeNotifier`. Whenever data changes (e.g., test added, order created, result entered), it executes `notifyListeners()`. The UI screens use Flutter's built-in `ListenableBuilder`, which listens to these notifications and efficiently rebuilds only when data changes.

### B. Functional Flow (End-to-End Walkthrough)
1. **Test Master Setup:**
   - The lab administrator/technician opens the **1. Test Master** tab.
   - Existing tests (pre-loaded sample tests: *Complete Blood Count*, *Fasting Blood Glucose*, *Lipid Profile*) are displayed.
   - Typing in the search bar instantly filters tests matching the query.
   - Clicking "Add Test" reveals the form to register a new pathology test with validation.
2. **Placing a Test Order:**
   - The receptionist/technician switches to **2. Test Orders**.
   - Enters Patient Name, Contact Phone, chooses a test from the dropdown, and selects the date.
   - Clicking "Create Test Order" calls `PathologyService.createOrder()`, which automatically generates the next unique order number (e.g., `ORD-1003`).
   - The new order immediately appears in **Today's Orders** with a `Pending` badge.
3. **Entering Results & Finalizing Report:**
   - The technician switches to **3. Result Entry**.
   - Selects the patient order from the dropdown. The app displays the patient details and reference range.
   - Enters the measured **Test Result Value** and any **Technician Notes**.
   - Clicks **Mark Result as Completed**.
   - The status updates to `Completed`, and the report is listed under **Completed Test Reports**.
   - Clicking **View Report** opens the lab report dialog displaying all details, reference range, findings, and technician remarks.

---

## 5. Code Walkthrough by File

### 1. `lib/models/test_model.dart`
- **Class `PathologyTest`**: Encapsulates all attributes of a pathology test:
  - `id`: Unique identifier.
  - `name`: Full name of test (e.g. *Complete Blood Count*).
  - `code`: Standard test code (e.g. *CBC-01*).
  - `sampleType`: Specimen type required (e.g. *Blood*, *Serum*).
  - `normalRange`: Expected healthy reference range string (e.g. *13.5 - 17.5 g/dL*).
  - `price`: Test fee.

### 2. `lib/models/order_model.dart`
- **Class `TestOrder`**: Encapsulates a patient lab requisition:
  - `orderNumber`: Unique sequential ID (`ORD-1001`).
  - `patientName` & `patientPhone`: Patient demographics.
  - `test`: Reference to the `PathologyTest` ordered.
  - `orderDate`: Requisition date.
  - `resultValue`: Recorded lab finding (nullable until entered).
  - `technicianNotes`: Lab observations (nullable until entered).
  - `isCompleted`: Boolean flag (`true` when finalized, `false` while pending).

### 3. `lib/services/pathology_service.dart`
- **Singleton Pattern**: `factory PathologyService() => _instance;` ensures all screens interact with the same centralized data source.
- **`generateNextOrderNumber()`**: Increments `_orderCounter` to guarantee unique IDs without duplicates.
- **`getTodayOrders()`**: Filters orders matching `DateTime.now().year, month, day` as required by the assignment.
- **`searchTests(query)`**: Performs case-insensitive matching against test names.
- **`updateOrderResult(...)`**: Sets result values, toggles `isCompleted = true`, and invokes `notifyListeners()`.

### 4. `lib/screens/test_master_screen.dart`
- Uses `Form` and `TextFormField` with validator functions for input validation.
- Employs `ListenableBuilder(listenable: _service, ...)` to reactively re-render whenever a new test is added or the search query is modified.

### 5. `lib/screens/test_order_screen.dart`
- Dynamic dropdown populated directly from `_service.getAllTests()`.
- Built-in date picker (`showDatePicker`) defaulting to current date.
- Dedicated view for "Today's Orders" with a toggle switch to view all orders.

### 6. `lib/screens/result_entry_screen.dart`
- Dropdown selector linking directly to pending and completed orders.
- Dynamic form displaying the reference normal range for guidance.
- "View Report" modal dialogue rendering a formatted medical laboratory report.

---

## 6. Optimization Highlights
- **Zero Third-Party Dependency Overhead**: Uses standard Flutter SDK widgets and reactive primitives (`ChangeNotifier`, `ListenableBuilder`), ensuring instant startup and fast compile times.
- **Search Debouncing**: Employs a 300ms `Timer` debounce mechanism on the Test Master search bar so filtering only executes when the user finishes typing, conserving CPU cycles.
- **Responsive Layout**: Wrapped inside `ConstrainedBox(maxWidth: 1000)` so it displays well on both mobile screens and desktop web browsers.
- **Memory Management**: All `TextEditingController` instances are cleanly disposed of in `dispose()` lifecycle hooks.
