# METALCALC — COMPLETE APP DEVELOPMENT PLAN
## Industrial Metal Weight, Quantity & Cost Calculator

**Product Name:** MetalCalc  
**Platform:** Android + iOS  
**Framework:** Flutter + Dart  
**Architecture:** Feature-based architecture  
**State Management:** Riverpod  
**Navigation:** GoRouter  
**Local Database:** Drift + SQLite  
**UI Design:** Material 3 — Engineering Light and High-Contrast Dark  
**Primary Currency:** INR (₹)  
**Internet Requirement:** Offline-first application

---

# 1. PROJECT OVERVIEW

MetalCalc ek professional industrial metal calculation application hoga, jiska purpose metal manufacturers, fabricators, steel traders, engineers, purchase departments, workshop operators aur students ko accurate metal weight, material quantity aur cost calculate karne mein help karna hai.

Application mein user different metal shapes select kar sakega, dimensions enter karega, material choose karega aur required calculation generate kar sakega.

Application ka main focus hoga:

1. Accurate metal weight calculation.
2. Different metal shapes aur structural sections ka support.
3. Multiple metal materials aur alloys.
4. Industrial standard section database.
5. Weight, length, quantity aur cost calculations.
6. GST and pricing calculation.
7. Calculation history.
8. PDF reports and sharing.
9. Custom materials and custom densities.
10. Complete offline functionality.

Application ko sirf basic weight calculator nahi banana hai. Isko ek complete industrial metal calculation toolkit ke roop mein develop karna hai.

---

# 2. TARGET USERS

Application ke primary users:

- Metal fabrication companies.
- Steel manufacturers.
- Metal suppliers and distributors.
- Mechanical engineers.
- Civil engineers.
- Production engineers.
- Workshop owners.
- Purchase and estimation departments.
- Structural steel contractors.
- Students and technical professionals.

---

# 3. COMPLETE FEATURE LIST

## Module 1: Metal Weight Calculator

User different metal shapes ka weight calculate kar sakega.

Supported shapes:

### Bars
1. Round Bar
2. Square Bar
3. Hexagonal Bar
4. Flat Bar
5. Rectangular Bar

### Pipes and Tubes
6. Round Pipe
7. Square Tube
8. Rectangular Tube

### Sheets and Plates
9. Metal Sheet
10. Metal Plate
11. Circular Plate

### Structural Sections
12. Equal Angle
13. Unequal Angle
14. I Beam
15. H Beam
16. C Channel
17. T Section

### Additional Shapes
18. Rebar
19. Round Ring
20. Custom Section

Total initial target: 20 shape types.

Note: Structural sections aur complex shapes ke liye verified section catalogue data ya engineering geometry model use karna hoga.

## Module 2: Material Management

Application mein default materials:

### Steel
- Mild Steel
- Carbon Steel
- Stainless Steel 304
- Stainless Steel 316
- Stainless Steel 202
- Stainless Steel 430
- Alloy Steel
- Tool Steel

### Aluminium
- Aluminium 6061
- Aluminium 6063
- Aluminium 7075
- Aluminium 1100

### Copper and Alloys
- Copper
- Brass
- Bronze

### Other Metals
- Cast Iron
- Zinc
- Lead
- Titanium
- Nickel

User custom material bhi add kar sakega.

Custom material fields:
- Material Name
- Material Category
- Density
- Description
- Notes

Density editable honi chahiye, kyunki actual alloy grade, temper aur manufacturing specifications ke according density vary ho sakti hai.

## Module 3: Standard Section Catalogue

Industrial structural sections ke liye catalogue provide karna hai.

Categories:
- ISMB
- ISMC
- ISA
- ISHB
- RHS
- SHS
- CHS
- Standard plates

Catalogue mein:
- Section designation
- Standard name
- Height
- Width
- Web thickness
- Flange thickness
- Root radius, where applicable
- Cross-sectional area
- Published theoretical mass per meter
- Applicable standard and edition
- Source/reference

User section select karke length enter karega aur weight calculate kar sakega.

Important: Section designation aur actual dimensions ko recognized standards aur verified manufacturer/catalogue data se populate karna hai. Estimated dimensions ko official standard values ke roop mein present nahi karna hai.

## Module 4: Pricing Calculator

Features:
- Price per kg.
- Price per meter.
- Price per piece.
- Total material cost.
- Quantity calculation.
- GST percentage.
- Discount.
- Loading and transportation charges.
- Final payable amount.

## Module 5: Length Calculator

Features:
- Weight to length conversion.
- Length to weight conversion.
- Required length calculation.
- Total length for multiple pieces.
- Material density selection.
- Shape-based calculations.

## Module 6: Calculation History

Features:
- All saved calculations.
- Search history.
- Filter by date.
- Filter by shape.
- Filter by material.
- Filter by calculation type.
- View calculation details.
- Edit calculation.
- Duplicate calculation.
- Delete calculation.
- Export individual calculation.

## Module 7: Reports

Features:
- Daily calculation report.
- Weekly report.
- Monthly report.
- Material-wise report.
- Shape-wise report.
- Total calculated weight.
- Total quantity.
- Total estimated cost.
- PDF generation.
- Share reports.

## Module 8: Offline and Customization

Features:
- Offline calculations.
- Local SQLite database.
- Custom materials.
- Custom density.
- Custom pricing.
- Unit preferences.
- Decimal precision settings.
- Light and Dark themes.
- Default material selection.
- Calculation history backup/export.

---

# 4. COMPLETE SCREEN STRUCTURE

Application mein approximately **36 primary screens** planned hain, including the previously established 26-screen scope and additional screens required for a complete industrial workflow.

Reusable dialogs, validation states, empty states, loading states and confirmations alag se implement honge. Har dialog ko independent full screen count nahi kiya gaya hai.

## MODULE A: ONBOARDING AND HOME

### Screen 1 — Splash Screen

Purpose:
- Display MetalCalc logo.
- Display app name and version.
- Initialize local database.
- Load user preferences.
- Check onboarding completion.
- Navigate to Home or Onboarding.

### Screen 2 — Welcome / Onboarding

Purpose:
- Introduce MetalCalc.
- Explain metal weight calculation features.
- Explain offline functionality.
- Introduce material and shape library.
- Explain PDF reports.

### Screen 3 — Initial Preferences

User initial preferences select karega:

- Default measurement unit.
- Default weight unit.
- Currency.
- Decimal precision.
- Preferred theme.
- Default material.

### Screen 4 — Home Dashboard

Home screen application ka main dashboard hoga.

Sections:

1. Header with MetalCalc branding.
2. Offline Ready indicator.
3. Search bar.
4. Quick Calculate section.
5. Popular Shapes.
6. Material Library shortcut.
7. Standard Sections shortcut.
8. Recent Calculations.
9. Quick Tools.
10. Reports shortcut.

Quick actions:
- Calculate Weight.
- Calculate Length.
- Calculate Price.
- Browse Shapes.
- Browse Materials.

Bottom navigation:
- Home
- Calculate
- History
- Reports
- Settings

### Screen 5 — Global Search

Search functionality:

- Search metal shapes.
- Search materials.
- Search standard sections.
- Search saved calculations.
- Search calculation categories.

Search results category-wise display honge.

### Screen 6 — All Categories

Categories:
- Bars
- Pipes and Tubes
- Sheets and Plates
- Structural Sections
- Custom Shapes

User category select karke related shapes dekh sakega.

---

## MODULE B: SHAPE AND CALCULATOR

### Screen 7 — Shape Selection

Purpose:
- Available shapes display karna.
- Shape thumbnail or technical diagram show karna.
- Shape name and short description.
- Search and category filter.
- Popular shape shortcuts.

User kisi shape ko select karega toh corresponding dimension form open hoga.

### Screen 8 — Dynamic Dimension Input

Ye application ka most important screen hoga.

Is screen ka UI selected shape ke according dynamically change hoga.

Example:

Round Bar:
- Diameter.
- Length.
- Quantity.
- Material.

Round Pipe:
- Outer Diameter.
- Wall Thickness.
- Length.
- Quantity.
- Material.

Square Tube:
- Outer Width.
- Wall Thickness.
- Length.
- Quantity.
- Material.

Rectangular Tube:
- Outer Width.
- Outer Height.
- Wall Thickness.
- Length.
- Quantity.
- Material.

Flat Bar:
- Width.
- Thickness.
- Length.
- Quantity.
- Material.

Metal Plate:
- Length.
- Width.
- Thickness.
- Quantity.
- Material.

Additional fields:
- Price per kg.
- Unit selection.
- Calculation name.
- Notes.

### Screen 9 — Calculation Result

Display:
- Total weight.
- Weight per piece.
- Weight per meter.
- Selected shape.
- Material.
- Dimensions.
- Length.
- Quantity.
- Density.

Actions:
- Save Calculation.
- View Breakdown.
- Calculate Again.
- Share Result.
- Export PDF.

### Screen 10 — Calculation Breakdown

Detailed calculation show hogi.

Example:

1. Input dimensions.
2. Cross-sectional area.
3. Material density.
4. Weight per meter.
5. Total length.
6. Total weight.
7. Formula used.

User ko calculation transparent honi chahiye.

### Screen 11 — Shape Library

Purpose:
- All supported shapes display karna.
- Technical diagrams.
- Shape descriptions.
- Formula information.
- Supported dimensions.

### Screen 12 — Standard Section Catalogue

Purpose:
- ISMB, ISMC, ISA, ISHB and other sections browse karna.
- Section designation search.
- Standard filter.
- Dimensions and theoretical mass per meter.
- Select section and calculate weight.

---

## MODULE C: MATERIAL MANAGEMENT

### Screen 13 — Material List

Display:
- Default materials.
- Custom materials.
- Material categories.
- Density.
- Search and filter.

### Screen 14 — Material Details

Display:
- Material name.
- Grade.
- Category.
- Density.
- Description.
- Source/reference.
- Edit action.

### Screen 15 — Add/Edit Material

Fields:
- Material name.
- Grade.
- Category.
- Density.
- Description.
- Notes.

Validation:
- Name required.
- Density must be positive.
- Duplicate material warning.

Material save hone ke baad calculator mein available hona chahiye.

### Screen 16 — Material Selector

Calculator ke andar material selection ke liye reusable selection screen or bottom sheet.

Features:
- Search material.
- Recently used materials.
- Default materials.
- Custom materials.
- Density preview.

---

## MODULE D: HISTORY

### Screen 17 — Calculation History

Display:
- Calculation name.
- Shape.
- Material.
- Total weight.
- Date and time.
- Quantity.

Actions:
- View.
- Edit.
- Duplicate.
- Delete.
- Share.

### Screen 18 — History Filters

Filters:
- Date range.
- Material.
- Shape.
- Weight range.
- Calculation type.
- Cost range.

### Screen 19 — Calculation Details

Display:
- Complete calculation inputs.
- Formula.
- Calculation result.
- Material density.
- Price breakdown, if available.
- Created date.

Actions:
- Recalculate.
- Duplicate.
- Export.
- Delete.

---

## MODULE E: REPORTS

### Screen 20 — Reports Dashboard

Dashboard cards:
- Total calculations.
- Total weight calculated.
- Total quantity.
- Estimated total cost.

Report types:
- Daily.
- Weekly.
- Monthly.
- Material-wise.
- Shape-wise.

### Screen 21 — PDF Preview

Features:
- MetalCalc branding.
- Company details (optional).
- Calculation details.
- Dimensions.
- Material and density.
- Formula and result.
- Price and GST breakdown.
- Date and calculation ID.

Actions:
- Print.
- Save PDF.
- Share PDF.

---

## MODULE F: SETTINGS

### Screen 22 — Settings Dashboard

Options:
- General settings.
- Units and precision.
- Appearance.
- Default preferences.
- Data management.
- Help and About.

### Screen 23 — Units and Precision

Supported length units:
- Millimeter.
- Centimeter.
- Meter.
- Inch.
- Feet.

Supported weight units:
- Kilogram.
- Gram.
- Metric tonne.
- Pound.

Options:
- Decimal precision.
- Default units.
- Display formatting.

### Screen 24 — Appearance and Defaults

Options:
- Light theme.
- Dark theme.
- System theme.
- Default material.
- Default currency.
- Default quantity.

### Screen 25 — Data Management

Features:
- Export local data.
- Import supported backup.
- Clear calculation history.
- Restore default materials.
- Database backup.
- Delete local data with confirmation.

### Screen 26 — Help and About

Sections:
- How to use MetalCalc.
- Formula reference.
- Supported shapes.
- Material density explanation.
- Calculation accuracy disclaimer.
- App version.
- Contact and feedback.

---

## MODULE G: ADDITIONAL CALCULATORS

### Screen 27 — Price Calculator

Inputs:
- Weight.
- Rate per kg.
- Quantity.
- GST percentage.
- Discount.
- Additional charges.

Output:
- Subtotal.
- Discount.
- Taxable amount.
- GST.
- Final amount.

### Screen 28 — Length Calculator

Inputs:
- Shape.
- Material.
- Weight.
- Dimensions.

Output:
- Weight per meter.
- Calculated length.
- Total length for quantity.

### Screen 29 — Quantity Calculator

Inputs:
- Required total weight.
- Weight per piece.

Output:
- Required number of pieces.
- Actual total weight.
- Remaining weight difference.

### Screen 30 — Unit Converter

Conversions:
- mm to cm.
- mm to meter.
- inch to mm.
- feet to meter.
- kg to tonne.
- kg to pounds.

---

## MODULE H: ADVANCED INDUSTRIAL FEATURES

### Screen 31 — Custom Shape Calculator

User custom cross-sectional area input kar sakega or supported geometry parameters define kar sakega.

Modes:
- Direct area input.
- Custom dimensions.
- Custom density.

Result should clearly indicate that the calculation uses user-defined geometry or area.

### Screen 32 — Rebar Calculator

Inputs:
- Rebar diameter.
- Length.
- Quantity.
- Material.

Features:
- Theoretical unit weight.
- Total weight.
- Bar quantity.
- Total running length.

### Screen 33 — Batch Calculator

User multiple items ek hi calculation batch mein add kar sakega.

Example:
- 10 Round Bars.
- 20 Square Tubes.
- 5 Metal Plates.

Output:
- Item-wise weight.
- Material-wise weight.
- Total weight.
- Total estimated cost.

### Screen 34 — Batch Details

Features:
- Batch item list.
- Edit item.
- Remove item.
- Duplicate item.
- Total weight.
- Total cost.
- Export batch report.

### Screen 35 — Company Profile

Optional business information:
- Company name.
- Logo.
- Address.
- GSTIN.
- Contact details.

PDF reports mein use hoga.

### Screen 36 — Report Configuration

Options:
- Report title.
- Company details.
- Include formula.
- Include dimensions.
- Include material details.
- Include GST.
- Include notes.
- Select PDF layout.

---

# 5. INDUSTRIAL CALCULATION ENGINE

Calculation engine application ka core component hoga.

Calculation ko UI se separate rakha jayega.

Architecture:

```text
User Input
   ↓
Input Validation
   ↓
Unit Normalization
   ↓
Shape Geometry Engine
   ↓
Material Density Lookup
   ↓
Weight Calculation Engine
   ↓
Pricing Engine
   ↓
Result Generation
   ↓
History Database
```

Internal calculations standard SI-compatible units mein perform hongi.

## 5.1 Basic Weight Formula

For a constant cross-section:

Weight (kg) = Area (mm²) × Length (m) × Density (kg/m³) × 0.000001

Where:

- Area = Cross-sectional area.
- Length = Total length in meters.
- Density = Material density.
- Weight = Total weight in kilograms.

For multiple identical pieces:

Total Weight = Single Piece Weight × Quantity.

## 5.2 Round Bar

Formula:

Area = π × D² / 4

Weight = Area × Length × Density × 10⁻⁶

Where:
- D = Diameter in mm.

## 5.3 Round Pipe

Formula:

Area = π / 4 × (OD² − ID²)

ID = OD − 2 × Thickness

Weight = Area × Length × Density × 10⁻⁶

Validation:
- OD > 0.
- Thickness > 0.
- 2 × Thickness < OD.

## 5.4 Square Bar

Formula:

Area = Side × Side

Weight = Area × Length × Density × 10⁻⁶

## 5.5 Square Tube

Formula:

Area = Outer Width² − Inner Width²

Inner Width = Outer Width − 2 × Thickness

Weight = Area × Length × Density × 10⁻⁶

## 5.6 Rectangular Bar

Formula:

Area = Width × Height

Weight = Area × Length × Density × 10⁻⁶

## 5.7 Rectangular Tube

Formula:

Area = (Outer Width × Outer Height) − (Inner Width × Inner Height)

Inner Width = Outer Width − 2 × Thickness

Inner Height = Outer Height − 2 × Thickness

Weight = Area × Length × Density × 10⁻⁶

This formula assumes uniform wall thickness and sharp idealized corners. Actual rounded-corner section geometry should use the manufacturer's section data or a geometry model that accounts for corner radii.

## 5.8 Flat Bar

Formula:

Area = Width × Thickness

Weight = Area × Length × Density × 10⁻⁶

## 5.9 Metal Sheet / Plate

Volume = Length × Width × Thickness

Weight = Volume × Density × 10⁻⁹

Where all three dimensions are in mm.

## 5.10 Circular Plate

Area = π × Diameter² / 4

Weight = Area × Thickness × Density × 10⁻⁹

## 5.11 Hexagonal Bar

Formula:

Area = (√3 / 2) × Across Flats²

Weight = Area × Length × Density × 10⁻⁶

The dimension must clearly identify whether the input is across flats or across corners.

## 5.12 Equal Angle

For idealized sharp-corner L geometry:

Area = Thickness × (Leg A + Leg B − Thickness)

For equal angle:

Area = Thickness × (2 × Leg − Thickness)

Actual rolled angles require root and toe radii corrections or verified catalogue area.

## 5.13 Unequal Angle

Idealized sharp-corner formula:

Area = Thickness × (Leg A + Leg B − Thickness)

For actual rolled sections, use verified section properties.

## 5.14 I Beam / H Beam

Approximate sharp-corner geometry:

Area = (Overall Height × Web Thickness) + 2 × Flange Width × (Flange Thickness − Web Thickness)

This simplified formula assumes the web extends through the overall height and requires consistent geometry interpretation.

Production calculation should use actual standard catalogue area or a fully defined geometry model that includes fillets and root radii.

## 5.15 C Channel

For a simplified sharp-corner channel:

Area = (Web Height × Web Thickness) + 2 × (Flange Width − Web Thickness) × Flange Thickness

For real rolled channels, catalogue area is preferred.

## 5.16 T Section

Approximate sharp-corner formula:

Area = (Flange Width × Flange Thickness) + (Web Thickness × (Overall Height − Flange Thickness))

For rolled T sections, use actual catalogue properties.

## 5.17 Rebar

Theoretical weight per meter:

Weight per meter = D² / 162

Where D is in mm and the output is approximately kg/m for steel density near 7850 kg/m³.

More generally, calculate using the circular cross-sectional area and the selected material density.

The D²/162 formula is a conventional approximation, not a substitute for actual product mass specifications.

---

# 6. STANDARD SECTION CALCULATION

Industrial structural sections ke liye catalogue-based calculation preferred hoga.

Example:

User selects:
- Section Type: ISMB
- Designation: ISMB 200
- Length: 6 meters
- Quantity: 4

Catalogue provides:
- Verified theoretical mass per meter.

Formula:

Total Weight = Mass per Meter × Length × Quantity

For example, if a catalogue record provides 25 kg/m:

Total Weight = 25 × 6 × 4 = 600 kg.

The 25 kg/m is only an illustrative value here, not a verified ISMB 200 specification.

Catalogue data should include:
- Source.
- Standard.
- Edition/year.
- Section designation.
- Actual published dimensions.
- Cross-sectional area.
- Published mass per meter.

Do not calculate structural sections using approximate dimensions if an authoritative section table is available.

---

# 7. MATERIAL DENSITY DATABASE

Every material will have a density value stored in the database.

Illustrative nominal densities:

| Material | Density (kg/m³) |
|---|---:|
| Mild Steel | 7850 |
| Stainless Steel 304 | 8000 |
| Stainless Steel 316 | 8000 |
| Aluminium 6061 | 2700 |
| Aluminium 6063 | 2700 |
| Copper | 8960 |
| Brass | 8500 |
| Bronze | 8800 |
| Cast Iron | 7200 |
| Zinc | 7140 |
| Lead | 11340 |
| Titanium | 4500 |

Important:

These are typical nominal values for preliminary calculations. Actual density depends on grade, alloy composition, temper and material specification.

For industrial accuracy:
- Maintain grade-specific density.
- Record the density source.
- Allow custom density.
- Store the density used at calculation time.
- Do not silently change historical calculation results when material density is updated.

---

# 8. INDUSTRIAL ACCURACY AND VALIDATION

Application ko professional use ke liye reliable banana hai.

## Input Validation

Every shape must have its own validation rules.

Examples:

Round Pipe:
- OD must be greater than zero.
- Wall thickness must be greater than zero.
- Wall thickness must be less than half the OD.

Rectangular Tube:
- Outer width and height must be positive.
- Wall thickness must be positive.
- Inner dimensions must remain positive.

Plate:
- Length, width and thickness must be positive.

## Calculation Precision

- Store calculations using double precision.
- Avoid rounding intermediate calculations.
- Round only for display and final reporting.
- Make decimal precision configurable.
- Keep unrounded values for audit and recalculation.

## Manufacturing Tolerances

Real metal products can differ from nominal dimensions.

Application should distinguish:

1. Theoretical weight.
2. Catalogue theoretical mass.
3. Actual measured weight (if user enters it).

Theoretical weight is not guaranteed shipment weight. Manufacturing tolerances, corner radii, coating, surface finish and actual alloy composition can cause differences.

## Calculation Traceability

Every saved calculation should store:
- Formula version.
- Shape type.
- Input dimensions.
- Dimension units.
- Material grade.
- Density used.
- Catalogue source/reference, if applicable.
- Calculated area.
- Weight per meter.
- Final weight.
- Calculation timestamp.

This makes calculations auditable and reproducible.

---

# 9. PRICING AND GST ENGINE

Price Calculation:

Material Subtotal = Total Weight × Rate per kg

Discount Amount = Material Subtotal × Discount Percentage / 100

Taxable Amount = Material Subtotal − Discount Amount + Applicable Additional Charges

GST Amount = Taxable Amount × GST Percentage / 100

Grand Total = Taxable Amount + GST Amount

If applicable, CGST and SGST or IGST should be displayed based on the transaction's tax configuration. Do not assume a GST rate or tax treatment automatically.

Example:

- Total Weight = 100 kg.
- Rate = ₹80/kg.
- Material Subtotal = ₹8,000.
- Discount = 5%.
- GST = 18% (illustrative only).

The app should allow the user to configure the applicable rate and tax type.

---

# 10. DATABASE ARCHITECTURE

Database: Drift + SQLite.

Tables:

## Materials Table

Fields:
- `id`
- `name`
- `grade`
- `category`
- `density`
- `densityUnit`
- `description`
- `isCustom`
- `createdAt`
- `updatedAt`

## Calculations Table

Fields:
- `id`
- `calculationName`
- `shapeType`
- `materialId`
- `materialNameSnapshot`
- `densitySnapshot`
- `dimensionsJson`
- `length`
- `quantity`
- `unitWeight`
- `totalWeight`
- `pricePerKg`
- `subtotal`
- `taxAmount`
- `grandTotal`
- `formulaVersion`
- `createdAt`

## Standard Sections Table

Fields:
- `id`
- `standardName`
- `designation`
- `sectionType`
- `dimensionsJson`
- `crossSectionArea`
- `massPerMeter`
- `sourceReference`
- `edition`
- `updatedAt`

## Calculation Batches Table

Fields:
- `id`
- `batchName`
- `totalWeight`
- `totalCost`
- `createdAt`

## Batch Items Table

Fields:
- `id`
- `batchId`
- `calculationId`
- `quantity`
- `itemWeight`
- `totalWeight`

## Preferences Table

Fields:
- `id`
- `preferenceKey`
- `preferenceValue`

Database should be designed to support future migrations and preserve historical calculation snapshots.

---

# 11. TECHNICAL ARCHITECTURE

Technology stack:

Frontend:
- Flutter
- Dart
- Material 3
- Google Fonts

State Management:
- Riverpod 3

Navigation:
- GoRouter

Database:
- Drift
- SQLite

PDF:
- pdf
- printing

Sharing:
- share_plus

Utilities:
- intl
- uuid
- shared_preferences

Suggested project structure:

```text
lib/
│
├── main.dart
├── app.dart
│
├── core/
│   ├── theme/
│   ├── routing/
│   ├── constants/
│   ├── utils/
│   ├── validators/
│   └── widgets/
│
├── features/
│   ├── onboarding/
│   ├── home/
│   ├── search/
│   ├── shapes/
│   ├── calculator/
│   ├── materials/
│   ├── standard_sections/
│   ├── history/
│   ├── reports/
│   ├── settings/
│   ├── pricing/
│   ├── length_calculator/
│   ├── batch_calculator/
│   └── help/
│
├── calculation_engine/
│   ├── geometry/
│   ├── calculators/
│   ├── pricing/
│   └── unit_conversion/
│
├── data/
│   ├── database/
│   ├── models/
│   ├── repositories/
│   └── datasources/
│
└── shared/
    └── widgets/
```

---

# 12. TESTING STRATEGY

Testing must be done at multiple levels.

## Unit Testing

Test:
- All shape formulas.
- Weight calculations.
- Density handling.
- Unit conversions.
- Price calculations.
- GST calculations.
- Input validations.
- Quantity calculations.

## Widget Testing

Test:
- Home screen.
- Shape selection.
- Material selection.
- Dimension input forms.
- Calculation result.
- History.
- Theme switching.
- Navigation.

## Integration Testing

Test complete user journeys:

Journey 1:
Home → Shape Selection → Round Bar → Dimensions → Material → Result → Save → History.

Journey 2:
Home → Round Pipe → Enter OD and Thickness → Calculate → Breakdown.

Journey 3:
Materials → Add Custom Material → Calculator → Select Custom Material → Calculate.

Journey 4:
History → Select Calculation → View Details → Export PDF.

Journey 5:
Batch Calculator → Add Multiple Items → Calculate Total → Generate Report.

## Calculation Verification

Every formula should be compared against:
- Independent engineering calculations.
- Trusted manufacturer catalogues.
- Applicable standards.
- Verified sample calculations.

All expected outputs should have a documented reference and tolerance.

---

# 13. DEVELOPMENT ROADMAP

Development should happen in phases.

## Phase 1 — Foundation (Already Completed)

- Flutter project setup.
- Dependencies.
- App theme.
- Routing.
- Bottom navigation.
- Shared widgets.
- Initial calculation engine.
- Material repository.
- Placeholder screens.
- Theme switching.
- Basic tests.

## Phase 2 — Core Calculator

- Shape models.
- Shape catalogue.
- Material selection.
- Dynamic dimension forms.
- Shape validation.
- Weight calculation.
- Result screen.
- Calculation breakdown.
- Unit tests.

## Phase 3 — Database

- Drift setup.
- Material persistence.
- Calculation persistence.
- History integration.
- Custom material CRUD.
- Database migrations.

## Phase 4 — All Shapes

- Round Bar.
- Square Bar.
- Hexagonal Bar.
- Flat Bar.
- Round Pipe.
- Square Tube.
- Rectangular Tube.
- Metal Plate.
- Circular Plate.
- Equal Angle.
- Unequal Angle.
- I Beam.
- H Beam.
- C Channel.
- T Section.
- Rebar.
- Custom Shape.

## Phase 5 — Industrial Catalogue

- ISMB.
- ISMC.
- ISA.
- ISHB.
- RHS.
- SHS.
- CHS.
- Standard dimensions.
- Mass per meter.
- Catalogue search.
- Catalogue source and edition tracking.

## Phase 6 — Pricing and Advanced Calculators

- Price calculator.
- Length calculator.
- Quantity calculator.
- Unit converter.
- GST.
- Discount.
- Additional charges.

## Phase 7 — Reports and Batch Calculations

- Batch calculator.
- Batch details.
- Reports dashboard.
- PDF export.
- Print.
- Share.
- Company profile.
- Report configuration.

## Phase 8 — Final Quality Assurance

- UI testing.
- Calculation verification.
- Database testing.
- Offline testing.
- Android testing.
- iOS testing.
- Performance testing.
- Error handling.
- App icon.
- Splash screen.
- Store screenshots.
- Play Store and App Store release.

---

# 14. FINAL PRODUCT EXPECTATION

MetalCalc ka final version ek complete offline-first industrial metal calculation application hoga.

User application open karke:

1. Metal shape select kar sakega.
2. Dimensions enter kar sakega.
3. Material grade choose kar sakega.
4. Weight calculate kar sakega.
5. Detailed formula breakdown dekh sakega.
6. Price and GST calculate kar sakega.
7. Multiple pieces ka total weight nikal sakega.
8. Standard structural sections select kar sakega.
9. Custom materials add kar sakega.
10. Calculations save kar sakega.
11. History access kar sakega.
12. Multiple items ka batch estimate bana sakega.
13. PDF reports generate kar sakega.
14. Reports share and print kar sakega.
15. Internet ke bina core calculations use kar sakega.

## FINAL DEVELOPMENT PRINCIPLE

MetalCalc ko ek professional engineering tool ki tarah develop karna hai, sirf ek visually attractive calculator ki tarah nahi.

Priority order:

1. Calculation accuracy.
2. Verified material and section data.
3. Input validation.
4. Reliable offline database.
5. Easy user experience.
6. Professional UI.
7. Reports and sharing.
8. Performance and stability.

**Important:** Theoretical geometry, published section mass, actual measured weight aur manufacturing tolerances ko application mein clearly distinguish karna hai. Kisi approximate result ko certified industrial measurement ke roop mein display nahi karna hai.

**Final Goal:** MetalCalc — A Complete Industrial Metal Weight, Quantity and Cost Calculation Platform.
