Database Schema Document

Project: Trace-to-Sketch AR Utility
Lead Developer / Product Owner: Malik Ehsan Awan
Platform: iOS & Android (Flutter)
Architecture: 100% On-Device / Zero-Cloud

1. Data Strategy
Because the app operates 100% on-device and requires no cloud synchronization, a heavy SQL
database is unnecessary. A lightweight, fast NoSQL key-value store like Hive or SharedPreferences
is optimal for storing user configurations and local file references.
2. Local Storage Boxes (Hive Structure)
2.1 Box 1: UserSettings
Stores persistent preferences to ensure the user doesn't have to reconfigure the app every session.

Key Data Type Description

Default
Value

isFirstLaunch bool

Determines if onboarding
tutorials should display.

true

defaultOpacity double

The last used opacity level in the
Tracing View.

0.5

lastUsedThreshold int

The last used slider value in the
Stencil Editor.

128

premiumFontsUnlocked List<String>

IDs of fonts unlocked during the
current session via Ads.

[]

2.2 Box 2: SavedProjects (Optional)
Stores metadata about the stencils the user has exported, allowing them to view a history within the
app.

Key Data Type Description

id

String
(UUID)

Unique identifier for the local file.

localPath String

The absolute file path to the generated image in the device's
application documents directory.
timestamp DateTime When the stencil was created.
type String Enum string: stencil , calligraphy , or trace .