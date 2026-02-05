Product Requirements Document (PRD)
Product Name

Bedrock

Platform

Android

Version

v1.0 (Offline MVP)

Document Purpose

This document defines the complete functional, technical, design, and non-functional requirements for the Android application Bedrock. It serves as the single source of truth for development, ensuring consistency, scope control, and quality across all implementation stages.

1. Product Overview
1.1 Product Vision

Bedrock is a calm, reliable, offline-first productivity application that combines note-taking and day-wise task management in a clean, minimal interface inspired by Google’s Material 3 design system. The app prioritizes focus, privacy, and simplicity over feature overload.

1.2 Problem Statement

Most productivity applications today are either cloud-dependent, cluttered with unnecessary features, or distracting by design. Users often want a lightweight, fast, and private tool that works reliably without requiring accounts, internet access, or subscriptions.

1.3 Solution

Bedrock provides a distraction-free environment where users can:

Capture notes quickly

Plan and complete daily tasks

Track basic productivity progress
All without internet access, accounts, or data leaving the device.

2. Target Audience

Primary users:

Students

Individual professionals

Privacy-conscious users

Minimalism-focused productivity users

Secondary users:

Developers

Offline-first app users

Users dissatisfied with bloated note/task apps

3. Core Principles

Offline-first by design

Minimalism over feature quantity

Privacy by default

Native Android look and feel

Stability and performance over experimentation

4. Platform & Technical Stack

Platform: Android only

Language: Kotlin

UI Framework: Jetpack Compose

Architecture: MVVM

Minimum SDK: Android 9 (API 28)

Target SDK: Latest stable Android version

5. Offline & Privacy Requirements

The app must work fully without an internet connection

No internet permissions may be requested

No analytics, tracking, ads, or background services

No cloud sync, login system, or backend services

All user data must remain on the device

6. Data Storage
6.1 Storage Mechanisms

Room Database: Notes and Tasks

DataStore (Preferences): Theme and app settings

6.2 Data Safety

Notes must auto-save

Empty notes must not be persisted

Database operations must not block the main thread

Data loss warnings must be clearly stated in Terms & Conditions

7. App Navigation Structure
7.1 Primary Navigation

Bottom Navigation Bar with exactly three tabs:

Notes

Tasks

Stats

No side drawers, no complex nested navigation.

8. Notes Module
8.1 Notes List Screen

Displays all notes in a scrollable list

Floating Action Button (FAB) to create a new note

Pinned notes appear at the top

Search functionality

Long-press actions (pin, delete)

8.2 Create / Edit Note Screen

Auto-save enabled

No manual save button

Save triggered on back navigation or app backgrounding

Keyboard-focused UX

8.3 Notes Data Model

ID (UUID)

Title

Content

Pinned state

Created timestamp

Updated timestamp

9. Tasks Module
9.1 Tasks Overview

Day-wise task management

Default view shows tasks for today

Swipe gestures or date selector for changing days

9.2 Task Item Behavior

Task title

Checkbox to mark completion

Visual feedback on completion

Optional haptic feedback

9.3 Daily Completion Logic

When all tasks for a day are completed:

Trigger a one-time congratulatory state

Display encouragement without aggressive gamification

9.4 Tasks Data Model

ID (UUID)

Title

Assigned date

Completion status

Completion timestamp (optional)

10. Stats (Productivity) Module
10.1 Purpose

To provide lightweight, encouraging insights into task completion behavior without pressure or competition.

10.2 Metrics Displayed

Tasks completed today

Weekly task completion

Current streak (days with completed tasks)

Best-performing day (weekly)

10.3 UX Tone

Neutral and supportive

No negative feedback

No rankings or comparisons

11. Theme & Appearance
11.1 Supported Theme Modes

System Default

Light Mode

Dark Mode

11.2 Behavior

Default follows system theme

Instant switching without app restart

User preference stored using DataStore

11.3 Design Guidelines

Material 3 compliance

Material You dynamic colors on Android 12+

Fallback color schemes for older versions

No hardcoded colors

12. Design System Requirements

Material 3 components only

Consistent padding and typography

Smooth, subtle animations

No custom design system outside Material guidelines

13. Settings & Informational Sections
13.1 Settings

Theme selection

Access to informational pages

13.2 About Application

Explains:

Purpose of Bedrock

Offline-first nature

Privacy-focused design

13.3 Terms & Conditions

Must clearly state:

App is provided “as is”

Data is stored locally

Developer not responsible for data loss

No data collection or internet usage

13.4 App Information

Displays:

App name

Version

Platform

Storage type

Internet usage (None)

Developer name

All informational pages must be:

Read-only

Offline

Simple and clean in layout

14. Performance Requirements

Cold start under ~1.5 seconds

Smooth scrolling (60fps where possible)

No unnecessary recompositions

Efficient database queries

15. Accessibility Requirements

Dynamic font scaling

Proper contrast in light and dark modes

Screen reader compatibility

Adequate touch target sizes

16. Explicitly Out of Scope (v1)

AI features

Backend services

Cloud sync

Login or user accounts

Notifications and reminders

Ads and monetization

External integrations

17. APK & Build Requirements

Properly signed release APK

Semantic versioning (e.g., 1.0.0)

No unnecessary permissions

Stable release configuration

18. Code Quality & Development Rules

Clean, modular package structure

No business logic in Composables

Strings externalized

No deprecated APIs

Maintainable and readable codebase

19. Success Criteria

Stable offline operation

Zero critical crashes

Smooth UX across devices

Clear user understanding of app purpose

20. Final Statement

Bedrock is designed to be a foundation-level productivity tool—simple, dependable, and built to last. Every design and technical decision must reinforce calm usability, privacy, and reliability. Scope discipline is critical; future features must not compromise the core philosophy established in this document.