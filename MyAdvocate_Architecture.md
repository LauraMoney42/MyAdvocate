# IEP/504 Navigator Architecture

## System Architecture Diagram

```mermaid
graph TB
    subgraph "iOS Application"
        UI[SwiftUI Views]
        NC[Navigation Controller]
        QE[Question Engine]
        VAL[Validation Layer]
    end

    subgraph "Business Logic"
        AI[AI Processor]
        SL[State Law Engine]
        RG[Report Generator]
        AC[Accommodation DB]
    end

    subgraph "Data Layer"
        CD[Core Data<br/>Local Storage]
        KC[Keychain<br/>Secure Storage]
        UD[UserDefaults<br/>Settings]
    end

    subgraph "External Services"
        API[AI API<br/>OpenAI/Claude]
        ENC[Encryption Layer]
    end

    subgraph "Export Layer"
        PDF[PDF Generator]
        EM[Email Composer]
        PR[Print Services]
    end

    UI --> QE
    QE --> VAL
    VAL --> AI
    AI --> SL
    SL --> AC
    AC --> RG
    RG --> CD
    CD --> KC
    KC --> UD

    AI -.-> ENC
    ENC -.-> API

    RG --> PDF
    PDF --> EM
    PDF --> PR

    style UI fill:#e1f5fe
    style CD fill:#fff3e0
    style API fill:#fce4ec
    style PDF fill:#e8f5e9
```

## Component Details

### Presentation Layer
**SwiftUI Views**
- Onboarding flow
- Question screens
- Progress indicators
- Results display
- Settings interface

**Navigation Controller**
- Tab navigation
- Modal presentations
- Step-by-step flow management

### Business Logic Layer
**Question Engine**
- Adaptive questioning based on responses
- Skip logic implementation
- Progress tracking

**AI Processor**
- Natural language processing
- Suggestion generation
- Context analysis
- Privacy filtering (no PII)

**State Law Engine**
- State-specific requirements database
- Timeline calculations
- Legal reference linking

**Accommodation Database**
- Common accommodations by condition
- Age-appropriate suggestions
- Success story patterns

### Data Layer
**Core Data**
- Session information
- Child profile (anonymized)
- Progress saves
- Generated reports

**Keychain**
- Sensitive preferences
- Export history
- Optional encryption keys

**UserDefaults**
- App settings
- State selection
- Notification preferences

### Security & Privacy
**Local First Architecture**
- All data stays on device
- No user accounts required
- No analytics or tracking
- Optional AI API calls contain no PII

**Data Handling**
- Anonymous child profiles
- No names or identifying info
- Automatic session clearing option
- Export only via user action

### Export Capabilities
**PDF Generation**
- Meeting preparation checklist
- Question lists
- Accommodation suggestions
- Rights and resources

**Sharing Options**
- Email to self
- Print for meeting
- Save to Files
- AirDrop to other devices

## Technology Stack

### iOS Development
- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Minimum iOS**: 16.0
- **Database**: Core Data
- **Security**: CryptoKit

### AI Integration (Optional)
- **Primary**: OpenAI GPT-4 API
- **Alternative**: Anthropic Claude API
- **Fallback**: On-device rule engine
- **Privacy**: API calls contain only categories, no personal data

### Third-Party Libraries
- **PDF Generation**: PDFKit (native iOS)
- **Markdown Rendering**: Native Text or MarkdownUI
- **Network**: URLSession (native)
- **JSON Parsing**: Codable (native)

## Data Flow

1. **User Input** → Anonymous profile creation
2. **Question Flow** → Adaptive path based on answers
3. **AI Enhancement** → Optional suggestions (no PII sent)
4. **State Requirements** → Pulled from local database
5. **Report Generation** → Compiled on device
6. **Export** → User-controlled sharing only

## Privacy Implementation

```swift
// Example privacy-first data structure
struct ChildProfile: Codable {
    let id: UUID  // Random, not linked to child
    let ageGroup: AgeGroup  // Not specific age
    let primaryConcerns: [ConcernCategory]  // Categories, not descriptions
    let stateCode: String  // State only, no district
    // No names, schools, or identifying information
}

enum AgeGroup: String, Codable {
    case preschool = "3-5"
    case elementary = "6-10"
    case middle = "11-13"
    case high = "14-18"
    case transition = "18-21"
}
```

## Deployment Strategy

### Phase 1: MVP
- Core questionnaire
- Basic report generation
- 5 key states

### Phase 2: Enhancement
- AI integration
- All 50 states
- Accommodation database

### Phase 3: Premium
- Meeting simulation
- Document templates
- Advocate network