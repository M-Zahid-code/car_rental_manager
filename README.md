# Car Rental Management System

A cross-platform mobile application built with **Flutter/Dart**, designed for car rental businesses in Pakistan to manage their fleet, customers, and bookings efficiently from a single app.

## Overview

This app streamlines the day-to-day operations of a car rental business — from tracking available vehicles to managing customer bookings and viewing business analytics — all in a clean, mobile-first interface.

## Features

- **Fleet Tracking** — Add, update, and monitor the status (available/rented/maintenance) of all vehicles in the fleet
- **Customer Management** — Store and manage customer profiles and rental history
- **Booking System** — Create and manage bookings, with future booking conflict detection to avoid double-booking a vehicle
- **Analytics Dashboard** — View key business metrics (bookings, revenue, fleet utilization) at a glance
- **User Authentication** — Secure login system for staff/admin access
- **Profile Photo Upload** — Upload and manage profile pictures for customers/staff
- **Local Data Persistence** — Lightweight local storage using SharedPreferences (no external database/server required)

## Screenshots

| Dashboard | Fleet Database |
|---|---|
| ![Dashboard](screenshots/dashboard_home.jpg) | ![Fleet Database](screenshots/fleet_database.jpg) |

| Add Vehicle | Bookings Log |
|---|---|
| ![Add Vehicle](screenshots/add_vehicle_form.jpg) | ![Bookings Log](screenshots/bookings_log.jpg) |

| Log New Booking | Analytics |
|---|---|
| ![Log Booking](screenshots/log_booking_form.jpg) | ![Analytics](screenshots/analytics_dashboard.jpg) |

| Settings |
|---|
| ![Settings](screenshots/app_settings.jpg) |

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** [add your state management approach, e.g. Provider/setState]
- **Local Storage:** SharedPreferences
- **Platform:** Android (cross-platform capable via Flutter)

## Getting Started

### Prerequisites
- Flutter SDK installed ([flutter.dev](https://flutter.dev))
- Android Studio or VS Code with Flutter/Dart plugins
- A connected Android device or emulator

### Installation

1. Clone the repository
   ```
   git clone https://github.com/M-Zahid-code/car-rental-management-system.git
   ```
2. Navigate to the project folder
   ```
   cd car-rental-management-system
   ```
3. Install dependencies
   ```
   flutter pub get
   ```
4. Run the app
   ```
   flutter run
   ```

## Project Motivation

This project was built as a semester project to address the practical needs of small-to-medium car rental businesses in Pakistan, many of which still rely on manual/paper-based tracking. The app aims to digitize fleet and booking management in a lightweight, easy-to-use format.

## Future Improvements

- Cloud-based backend integration for multi-device sync
- Push notifications for booking reminders
- Payment gateway integration
- Advanced reporting and export features (PDF/Excel)

## Author

**Muhammad Zahid**
BS Artificial Intelligence, The Islamia University of Bahawalpur
📧 malikzahidak@gmail.com
