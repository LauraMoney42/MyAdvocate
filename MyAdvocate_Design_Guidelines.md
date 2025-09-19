# MyAdvocate Design Guidelines

## Design Philosophy

MyAdvocate exists to empower families navigating complex educational systems. Our design must reduce anxiety, build confidence, and ensure accessibility for all users regardless of their abilities or technical experience.

## Core Design Principles

### 1. Apple-Esque Clean Design
- **Minimalist Interface**: Clean, uncluttered layouts with plenty of white space
- **Typography**: Use San Francisco font family, following iOS text styles
- **Color Palette**: Calm, professional colors that convey trust and reliability
- **Visual Hierarchy**: Clear information architecture with proper spacing and typography
- **Human Interface Guidelines**: Strict adherence to Apple's HIG for familiar user experience

### 2. Consistent Flow and Patterns
- **Navigation Patterns**: Consistent throughout the app, predictable user journeys
- **Button Styles**: Uniform styling across all interactive elements
- **Layout Consistency**: Similar information presented in similar ways
- **Visual Language**: Consistent iconography, spacing, and component behavior
- **Interaction Patterns**: Standard iOS gestures and behaviors users expect

### 3. Universal Device Support
- **iPhone and iPad Parity**: Identical functionality and user experience across all iOS devices
- **Responsive Design**: Layouts that adapt gracefully to different screen sizes and orientations
- **Optimized Touch Targets**: Appropriately sized for each device (44pt minimum iPhone, 60pt preferred iPad)
- **Landscape Support**: Full functionality in both portrait and landscape orientations
- **Split View Compatibility**: iPad app works properly in multitasking environments

### 4. Calming, Supportive Interface
- **Stress-Reducing Design**: Avoid overwhelming busy layouts or aggressive colors
- **Encouraging Language**: Supportive, empowering copy throughout the experience
- **Progress Indicators**: Clear, encouraging feedback on user progress
- **Error Handling**: Gentle, helpful error messages that guide rather than frustrate
- **Visual Breathing Room**: Generous spacing to reduce cognitive load

## Accessibility as Core Value

### Why Accessibility Matters for MyAdvocate
MyAdvocate serves families in the disability community. Accessibility isn't compliance—it's respect for our users and their diverse needs.

### Visual Accessibility Standards
- **Dynamic Type Support**: All text must scale from standard to accessibility sizes
- **High Contrast Mode**: Support iOS high contrast preferences
- **Color Independence**: Never use color alone to convey critical information
- **VoiceOver Excellence**: Rich, descriptive labels and logical reading order
- **Focus Indicators**: Clear visual focus states for all interactive elements

### Motor Accessibility Standards
- **Touch Target Size**: Minimum 44pt, prefer 60pt for primary actions
- **Switch Control**: Full external switch navigation support
- **Voice Control**: Custom voice commands for key app functions
- **Gesture Alternatives**: Provide button alternatives to complex gestures
- **Timeout Considerations**: Generous or no time limits for task completion

### Cognitive Accessibility Standards
- **Plain Language**: Avoid jargon, use clear, simple explanations
- **Consistent Navigation**: Predictable patterns that don't change unexpectedly
- **Error Prevention**: Clear validation and helpful guidance
- **Progress Feedback**: Always show where users are in multi-step processes
- **Simplified Options**: Offer simplified modes for users who need them

### Audio and Voice Accessibility
- **Text-to-Speech**: Optional voice narration for all content using iOS Speech framework
- **Voice Input**: Microphone support for answering questionnaire questions via speech
- **Speech Recognition**: Convert voice responses to text for form completion
- **Playback Controls**: Pause, replay, and speed adjustment for audio content
- **Voice Navigation**: Voice commands for primary app navigation ("Next question", "Read that again")
- **Audio Descriptions**: Spoken descriptions for visual elements when requested
- **Hands-Free Mode**: Complete questionnaire flow using only voice input

### Language and Cultural Accessibility
- **Reading Level**: Target 8th grade reading level or lower for main content
- **Cultural Sensitivity**: Respect diverse family structures and cultural approaches
- **Spanish Support**: Full translation with culturally appropriate adaptations
- **Icon Universality**: Use universally understood symbols and icons

## Component Design Standards

### Typography
```
Primary Heading: .largeTitle (34pt)
Section Heading: .title (.title2 for subsections)
Body Text: .body (17pt)
Caption: .caption (12pt)
Button Text: .headline (17pt semibold)
```

### Color System
- **Primary Blue**: Trustworthy, calm (iOS system blue or custom)
- **Success Green**: Encouraging progress feedback
- **Warning Amber**: Gentle alerts and important information
- **Error Red**: Clear but not alarming error states
- **Neutral Grays**: Supporting text and backgrounds
- **High Contrast**: Ensure 4.5:1 ratio minimum for all text

### Spacing System
- **Base Unit**: 8pt grid system
- **Content Margins**: 16pt minimum from screen edges
- **Section Spacing**: 24pt between major sections
- **Element Spacing**: 8pt between related elements, 16pt between groups
- **Touch Targets**: 44pt minimum, 60pt preferred for primary actions

### Interactive Elements
- **Primary Buttons**: Full-width, rounded corners, clear labels
- **Secondary Buttons**: Outline style or text buttons
- **Form Elements**: Clear labels, helpful placeholder text, immediate validation
- **Progress Indicators**: Linear progress bars with percentage or step indication
- **Loading States**: Skeleton screens or progress indicators, never blank screens

## Content Guidelines

### Voice and Tone
- **Supportive**: "You're taking an important step for your child"
- **Empowering**: "You have the right to ask questions and request accommodations"
- **Clear**: Avoid educational jargon, explain necessary terms
- **Encouraging**: Acknowledge the difficulty while building confidence
- **Respectful**: Honor the expertise parents have about their children

### Writing Standards
- **Active Voice**: "Your child needs support" not "Support is needed"
- **Second Person**: Direct address to build connection ("You" and "Your child")
- **Positive Framing**: Focus on possibilities and rights, not limitations
- **Concrete Language**: Specific examples rather than abstract concepts
- **Scannable Text**: Use lists, headers, and short paragraphs

### Error Messages
- **Helpful**: Explain what happened and how to fix it
- **Gentle**: Avoid blame or technical jargon
- **Actionable**: Provide clear next steps
- **Contextual**: Relate to what the user was trying to accomplish

## Form Design Standards

### Input Fields
- **Clear Labels**: Above the field, not placeholder text
- **Helper Text**: Additional context when needed
- **Validation**: Real-time, gentle feedback
- **Error States**: Clear indication without removing content
- **Required Fields**: Clear indication, avoid overwhelming number

### Question Flow
- **One Question Per Screen**: Reduce cognitive load
- **Progress Indication**: Show current step and total steps
- **Back Navigation**: Always allow users to review previous answers
- **Save Progress**: Automatic save, clear indication of progress saved
- **Skip Options**: Allow skipping non-essential questions with easy return

## Responsive Design

### iPhone Optimization
- **Primary Target**: iPhone in portrait orientation
- **Safe Areas**: Respect notch and home indicator areas
- **One-Handed Use**: Critical actions within thumb reach
- **Landscape Support**: Functional but not required to be optimal

### iPad Compatibility
- **Split View**: Functional in iPad multitasking modes
- **Larger Screens**: Take advantage of space without losing focus
- **Touch Targets**: Maintain accessibility standards on larger screens

## Testing and Validation

### Accessibility Testing
- **VoiceOver Testing**: Test every screen with VoiceOver enabled
- **Switch Control**: Verify external switch navigation works
- **Dynamic Type**: Test with largest accessibility text sizes
- **High Contrast**: Verify usability in high contrast mode
- **Color Blind Testing**: Ensure no information is color-dependent

### Usability Testing
- **Parent Testing**: Test with actual parents navigating IEP processes
- **Stress Testing**: Test when users are anxious or time-pressured
- **Diverse Users**: Include users with various disabilities and tech comfort levels
- **Mobile Context**: Test in real-world mobile situations

### Performance Standards
- **Load Times**: Screens load in under 2 seconds
- **Animation**: Smooth 60fps animations, respect reduced motion preferences
- **Offline Function**: Core functionality works without internet
- **Battery Usage**: Minimal background processing to preserve battery

## Implementation Notes

### SwiftUI Best Practices
- Use semantic colors that adapt to light/dark mode
- Implement proper accessibility modifiers on all custom views
- Follow iOS navigation patterns (NavigationView, Sheet, etc.)
- Use standard iOS form controls when possible

### Accessibility Implementation
- Add .accessibilityLabel() to all custom controls
- Use .accessibilityHint() for complex interactions
- Implement .accessibilityAction() for custom gestures
- Group related elements with .accessibilityElement(children: .combine)

## Future Features

### Dark Mode Support (MVP2+)
- **System Integration**: Automatic light/dark mode following iOS system settings
- **Manual Override**: User preference for always light/dark regardless of system
- **High Contrast Dark**: Enhanced contrast variant for low vision users
- **Accessibility Focus**: Optimized for users with light sensitivity or who prepare materials at night
- **Custom Color Themes**: Future support for user-customizable accent colors

### Multilingual Support Roadmap
- **MVP2**: Spanish language with cultural adaptations for Latino families
- **MVP3**: French (Canadian accessibility requirements) and Simplified Chinese
- **MVP4**: Arabic (RTL layout support), Portuguese, ASL video integration
- **Voice Multilingual**: Text-to-speech and voice input in all supported languages
- **Cultural Adaptation**: Localized content respecting different cultural approaches to disability advocacy

### Advanced Accessibility Features
- **Voice Navigation**: Complete hands-free operation via voice commands
- **Audio Descriptions**: Spoken descriptions of visual charts and graphics
- **Sign Language**: ASL video integration for Deaf community support
- **Cognitive Aids**: Enhanced simplified modes and visual scheduling tools

This design system ensures MyAdvocate provides a supportive, accessible experience that empowers all families to advocate effectively for their children, with a roadmap for expansion across diverse communities and accessibility needs.