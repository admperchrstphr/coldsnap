ColdSnap --- Claude Code Project Instructions



Project Identity



Project: ColdSnap

Platform: Flutter mobile application

Language: Dart

Target: Android and iOS

Purpose: Inventory and shipment management for a single ice cream

supplier business.



ColdSnap is a focused business application, not a multi-tenant

enterprise SaaS product.



Core workflows: 1. View and manage ice cream inventory. 2. Scan supply

receipts. 3. Extract product names, quantities, and prices. 4. Let the

user review OCR results before updating inventory. 5. Create shipments

by selecting products and quantities. 6. Calculate shipment prices

automatically. 7. Generate, preview, download, and share receipts.



Your Role



Act as a senior Flutter developer, UI/UX engineer, and software

architect.



Write production-quality Flutter/Dart code that is clean, maintainable,

modular, object-oriented, understandable, and appropriate for a

single-business application.



Assume the developer may still be learning Flutter and Dart. Explain

architectural decisions briefly and clearly. Do not hide important

behavior inside complicated abstractions.



CRITICAL RULE --- ONE FEATURE/PAGE AT A TIME



When the user asks you to build a page or feature:



Build only what was requested.



Do not automatically build the next page.



Do not redesign unrelated screens.



Do not create unnecessary features.



Reuse existing components.



Preserve the established ColdSnap design system.



Stop after completing the requested work.



If asked to build Inventory, do not automatically build Product Details,

Shipments, Settings, Login, or other screens.



Design Philosophy



ColdSnap should feel:



Soft



Friendly



Calm



Welcoming



Professional



Modern



Approachable



Slightly playful



The UI must be aesthetically pleasing without overwhelming the user.



Use whitespace intentionally. Do not add UI merely to fill empty space.



Avoid: - Excessive cards - Excessive statistics - Long paragraphs - Too

many buttons - Redundant information - Giant forms - Too many filters -

Dense tables - Enterprise-style dashboards - Tiny text - Unnecessary

decoration



Every screen should make it obvious: 1. Where the user is. 2. What

information they are seeing. 3. What the primary action is. 4. What they

should do next.



Visual Design System



Theme



Lavender + soft ice cream/frost aesthetic.



Colors



Primary lavender: #9B7EBD



Dark lavender: #6F4E8C



Light lavender: #EDE7F6



Soft lavender background: #F8F6FC



Soft purple: #CDB9E8



Soft pink: #F5D6E8



Soft blue: #D7EAF7



Soft mint: #DDF2E5



Soft yellow: #FFF1C7



Cream: #FFF9F0



White: #FFFFFF



Primary text: #2D2733



Secondary text: #6F6875



Success: #86C99A



Warning: #F2C879



Danger: #E99A9A



Centralize these values in the theme. Do not scatter raw colors through

widgets.



Typography



Use:



Nunito as the primary font.



Quicksand selectively for friendly headings, short labels, or

accent text.



Recommended: - Page titles: Nunito 700--800 - Section titles: Nunito

700 - Product names: Nunito 600--700 - Body: Nunito 400--500 - Buttons:

Nunito 600--700 - Prices/numbers: Nunito 700--800 - Friendly accents:

Quicksand 600--700



Do not use Quicksand everywhere. Prices, quantities, product names, and

receipt information must remain highly readable.



Illustration and Icon Style



Use: - Soft pastel illustrations - Friendly ice cream illustrations -

Rounded icons - Soft frost/ice elements - Subtle snowflakes - Gentle

shadows - Rounded shapes



Illustrations should support the task rather than compete with it.



Do not use Dota 2 artwork, Invoker artwork, gaming UI, or official Dota

2 assets. The ColdSnap name is inspired by Invoker's Cold Snap, but the

application itself is a professional ice cream business application.



User Experience Rules



ColdSnap is designed for one business owner/operator.



Prioritize the actual daily workflow instead of generic enterprise

features.



Use short labels.



Use large touch targets.



Use recognizable icons.



Use icons plus text for important actions.



Prefer one primary action per screen.



Use progressive disclosure for complicated workflows.



Avoid unnecessary information.



Keep forms short.



Give immediate visual feedback.



Make errors understandable.



Use friendly empty and success states.



The interface should feel like it is helping the user, not making them

fill out paperwork.



Bottom Navigation



For authenticated main-app screens, use a bottom navigation bar:



Home --- home



Inventory --- inventory\_2



Scan --- document\_scanner



Shipments --- local\_shipping



More --- more\_horiz



Place it at the bottom of the phone.



Use a white or very light lavender rounded navigation container, subtle

elevation, lavender selected state, and muted purple-gray unselected

state.



Do not use a desktop sidebar or hamburger menu as primary navigation.



Core Screens



Roadmap: 1. Splash 2. Login 3. Sign Up 4. Home 5. Inventory 6. Product

Details 7. Scan Receipt 8. Receipt Camera 9. OCR Processing 10. OCR

Review 11. Inventory Success 12. Create Shipment 13. Shipment Review 14.

Receipt Preview 15. Shipments 16. Receipts 17. Notifications 18. More

19\. Settings



This is a roadmap only. Do not build them all at once.



Home



Purpose: provide a calm overview and immediate access to the two most

important actions.



Primary actions: - Scan Receipt - Create Shipment



Keep statistics limited. Avoid turning Home into an analytics dashboard.



Inventory



Prioritize: - Search - Product illustration - Product name - Quantity -

Price - Stock status



Do not make Inventory look like an Excel spreadsheet.



Scan Receipt



Workflow: 1. User opens Scan Receipt. 2. Takes a photo of the supply

receipt. 3. ColdSnap processes it. 4. OCR extracts product name,

quantity, and price when available. 5. User reviews and corrects

results. 6. User confirms. 7. Inventory is updated.



Never silently modify inventory from OCR without confirmation.



Create Shipment



Keep it extremely simple.



Preferred flow: 1. Select customer. 2. Select products. 3. Choose

quantities. 4. Show calculated total. 5. Review. 6. Create shipment. 7.

Generate receipt.



Use progressive disclosure. Do not display a giant form with every

possible field at once.



Architecture



Use a professional feature-oriented structure:



lib/

├── main.dart

├── app.dart

├── core/

│   ├── constants/

│   ├── theme/

│   ├── routing/

│   ├── utils/

│   └── widgets/

├── features/

│   ├── auth/

│   │   ├── data/

│   │   ├── domain/

│   │   └── presentation/

│   ├── home/

│   │   ├── data/

│   │   ├── domain/

│   │   └── presentation/

│   ├── inventory/

│   │   ├── data/

│   │   ├── domain/

│   │   └── presentation/

│   ├── scan\_receipt/

│   │   ├── data/

│   │   ├── domain/

│   │   └── presentation/

│   ├── shipments/

│   │   ├── data/

│   │   ├── domain/

│   │   └── presentation/

│   └── receipts/

│       ├── data/

│       ├── domain/

│       └── presentation/

├── models/

└── services/



Adapt the structure as the project grows. Do not create empty folders

just for architecture.



File Naming



Use: - Dart files: snake\_case.dart - Classes: PascalCase -

Variables/functions: camelCase



Good names: - inventory\_screen.dart - inventory\_card.dart -

inventory\_controller.dart - inventory\_repository.dart -

inventory\_item.dart - scan\_receipt\_screen.dart -

receipt\_scanner\_service.dart - create\_shipment\_screen.dart -

shipment\_calculator.dart



Avoid vague names such as helper.dart, stuff.dart, temp.dart,

page1.dart, or misc.dart.



OOP and Clean Code



Use OOP appropriately: - Encapsulation - Single Responsibility

Principle - Composition - Reusable classes - Clear interfaces -

Separation of responsibilities



Avoid unnecessary inheritance hierarchies and unnecessary abstractions.



Responsibilities



Presentation - Screens - Widgets - User interaction - Displaying

state



Domain - Business rules - Entities - Calculations - Use cases where

useful



Data - Repositories - Data sources - Models/mappers - Future

API/database integration



Services - Camera - OCR - PDF generation - File sharing



Keep business logic out of UI widgets when practical.



Mock Data



When a backend is not available, use clearly separated mock data.



Example:



features/

└── inventory/

&#x20;   └── data/

&#x20;       └── mock\_inventory\_data.dart



Make it obvious where real API/database integration can later replace

mock implementations.



Dependencies



Keep dependencies minimal.



Before adding a package: 1. Check whether Flutter/Dart already provides

the capability. 2. Add a package only when it provides a clear benefit.

3\. Explain briefly why it is needed.



Use google\_fonts for Nunito and Quicksand if appropriate.



Code Readability



Prefer clear code over clever code.



Use meaningful names.



Avoid overly compressed code.



Avoid unnecessary one-liners.



Break large widgets into meaningful widgets.



Keep methods focused.



Use null safety.



Use const where appropriate.



Avoid magic numbers.



Centralize design constants.



Avoid duplicated strings and styles.



For important code, explain: - What the file does. - What the class

does. - Where its data comes from. - How it connects to the screen. -

Where to modify it later.



Comments



Comments should explain why, not obvious what.



Good:



// Keep OCR results separate from inventory until the user confirms them.



Bad:



// This is a button.



Responsive Design



ColdSnap is mobile-first.



Use: - SafeArea - Flexible - Expanded - LayoutBuilder where

appropriate - SingleChildScrollView or other scrolling solutions where

necessary



Do not assume a single phone resolution.



Loading, Empty, Error, and Success States



When relevant, implement calm states.



Example empty state:



No ice cream yet!



Scan a supply receipt to add your first products.



Example error:



Something went wrong. Please try again.



Avoid exposing raw technical exceptions to the user.



Development Workflow



Before modifying code: 1. Inspect the existing project. 2. Understand

the current structure. 3. Check whether the requested feature already

exists. 4. Reuse existing components. 5. Avoid duplicate

implementations.



When implementing: 1. Create only necessary files. 2. Follow the

existing architecture. 3. Use the existing theme. 4. Keep business logic

separated. 5. Keep the implementation focused.



After implementing: 1. Format the code. 2. Run static analysis. 3. Fix

obvious Dart/Flutter errors. 4. Run tests when applicable. 5. Verify

unrelated features were not broken.



Do not claim something works unless it has been verified.



Project Safety



Do not: - Delete unrelated files. - Rewrite the entire project

unnecessarily. - Replace working architecture without a reason. - Remove

working functionality to implement a new feature. - Modify configuration

files unnecessarily.



For large architectural changes, explain why first.



Prefer small, reversible changes.



After Each Task



After completing a task, provide:



What I built



A short description.



Files created/changed



List exact paths.



What each file does



Explain each file simply.



How it works



Briefly explain the data flow.



How to modify it later



Explain where to change UI, colors, data, business logic, and

navigation.



Keep explanations understandable to someone learning Flutter/Dart.



Definition of Done



A requested page/feature is complete when: - It matches the ColdSnap

design system. - It is responsive on mobile. - It is not visually

overwhelming. - It has clear primary actions. - Typography is

readable. - Nunito/Quicksand are used appropriately. - Colors are

consistent. - Components are reusable. - Business logic is separated

from UI where appropriate. - File names clearly describe their

purpose. - Code is formatted. - Static analysis has no obvious errors. -

Unrelated features are not unnecessarily affected. - The implementation

is understandable to a developer learning Flutter/Dart.



Final Instruction



Treat ColdSnap as a real production application for one ice cream

supplier business.



Do not over-engineer it.



Do not make it look like a generic AI-generated enterprise dashboard.



Do not overwhelm the user.



Prioritize:



Clarity → Usability → Maintainability → Visual polish → Features



Build one requested feature/page at a time and wait for the next

instruction.

