# Music Co

**A Real-Time Shared Music Listening Application**

Music Co is a Flutter-based music application designed to bring people together through shared listening experiences. Users can enjoy music, connect with friends, and explore a collaborative listening environment.

## Features

- User Authentication with Clerk
- Light Mode and Dark Mode
- Music Listening Experience
- Shared Listening Experiences
- Chat and Social Features
- Music Search
- User Profiles
- Music Rooms

*Some features are planned or under development.*

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Frontend development |
| Dart | Programming language |
| Clerk | User authentication |
| Supabase | Backend and database integration |
| Git & GitHub | Version control |
| Figma | UI/UX design |

## UI/UX Design

Music Co supports two visual themes:

- **Light Mode** - A clean and bright interface.
- **Dark Mode** - A comfortable dark interface.

Figma Designs:
- **Light Mode:** [View Figma Design](https://www.figma.com/design/06XmsJQM2GVODPiBW9X1l1/Music-Light-mode?node-id=0-1)
- **Dark Mode:** [View Figma Design](https://www.figma.com/design/pLxYOG87suTfVsu5ldo6Cc/Music-Co-Dark?node-id=0-1)

## Project Structure

```text
lib/
|-- app/
|-- core/
|   |-- app_colors.dart
|   |-- app_theme.dart
|-- features/
|   |-- authentication/
|   |   |-- screens/
|   |   |-- services/
|   |   |-- widgets/
|   |-- chat/
|   |-- compatibility/
|   |-- home/
|   |-- listening/
|   |-- mini_player/
|   |-- profile/
|   |-- rooms/
|   |-- search/
|   |-- settings/
|-- models/
|-- services/
|-- shared/

assets/
designs/
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/zunairaa29/Music-co.git
```

### 2. Open the Project

```bash
cd Music-co
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Environment Variables

Create a `.env` file in the project root using `.env.example` as a template.

Configure the following variables:

```env
SUPABASE_URL=your_supabase_url
SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
CLERK_PUBLISHABLE_KEY=your_clerk_publishable_key
```

**Important:** Never commit your actual `.env` file or secret keys to GitHub.

### 5. Run the Application

```bash
flutter run --dart-define-from-file=.env
```

## Git Workflow

The project uses separate development branches:

- `main` - Integrated project.
- `zunaira-dev` - Frontend development.
- `aayan-dev` - Backend and authentication development.

Changes are developed independently and integrated through Git merges.

## Development Team

**Zunaira**
- Flutter frontend development
- UI/UX implementation
- Light and Dark Theme development

**Aayan**
- Supabase database development
- Clerk authentication setup
- Backend integration

## Project Status

Music Co is actively under development.

The initial Flutter application setup and Clerk authentication have been implemented. Frontend features and Supabase integration are being developed.

---

**Built with Flutter and love by the Music Co team.**