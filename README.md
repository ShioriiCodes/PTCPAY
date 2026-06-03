# PTCPAY

<div align="center">

# 💳 PTCPAY

### Parent Teacher Council Payment Management System

A Desktop-Based Parent Teacher Council Payment Management System for Palawan State University – Occidental Cluster 3

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![SQLite](https://img.shields.io/badge/SQLite-Database-blue)
![Platform](https://img.shields.io/badge/Platform-Windows-green)
![Version](https://img.shields.io/badge/Version-1.0.0-orange)
![Status](https://img.shields.io/badge/Status-Development-yellow)

</div>

---

## 📖 Overview

PTCPAY is a desktop-based payment management system developed for the Parent Teacher Council (PTC) of Palawan State University – Occidental Cluster 3.

The system digitizes the recording, verification, monitoring, and reporting of PTC fee payments while maintaining a fully offline environment using SQLite.

### 🎯 Objectives

* Improve payment recording efficiency
* Reduce manual record-keeping errors
* Generate reports automatically
* Verify payment status instantly
* Manage PTC fee collections securely
* Provide reliable backup and restoration tools

---

## 🏫 Covered Campuses

* Quezon Campus
* Narra Campus
* Rizal Campus

---

## ✨ Features

### 🔐 Authentication & User Management

* User Login
* Logout
* Password Management
* Role-Based Access Control
* User Administration

### 👨‍🎓 Student Management

* Add Student
* Edit Student
* Search Student
* Student Status Monitoring
* Student Database Management

### 💰 PTC Fee Management

* Academic Year Setup
* Fee Configuration
* Active Fee Selection
* Fee History

### 🧾 Payment Management

* Record Payments
* Automatic Receipt Number Generation
* Transaction History
* Duplicate Payment Prevention

### ✅ Payment Verification

* Verify Student Payment Status
* Payment History Lookup
* Active Academic Year Validation

### 🖨️ Receipt Printing

* PDF Receipt Generation
* Print Preview
* Direct Printing
* Receipt Reprinting

### 📊 Reports & Analytics

* Paid Students Report
* Unpaid Students Report
* Daily Collection Report
* Monthly Collection Report
* Academic Year Summary
* PDF Export
* Report Printing

### 💾 Backup & Restore

* Database Backup
* Database Restore
* Backup History
* Database Statistics

### ⚙️ System Settings

* Receipt Configuration
* Security Settings
* System Information
* Activity Logs

---

## 🛠️ Technology Stack

| Technology       | Description          |
| ---------------- | -------------------- |
| Flutter Desktop  | Frontend Framework   |
| SQLite           | Embedded Database    |
| Provider         | State Management     |
| Dart             | Programming Language |
| PDF Package      | PDF Generation       |
| Printing Package | Receipt Printing     |

---

## 🏗️ System Architecture

```text
┌─────────────────────┐
│     Flutter App     │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│       SQLite        │
│     ptcpay.db       │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ Business Modules    │
├─────────────────────┤
│ Authentication      │
│ Students            │
│ PTC Fees            │
│ Payments            │
│ Verification        │
│ Receipts            │
│ Reports             │
│ Backup & Restore    │
└─────────────────────┘
```

---

## 👥 User Roles

### Campus Administrator

* Full System Access
* Manage Students
* Manage Users
* Manage Payments
* Generate Reports
* Backup & Restore Database
* Configure System Settings

### PTC Officer / Cashier

* Record Payments
* Verify Payments
* Print Receipts
* View Reports

---

## 🗄️ Database Tables

```sql
users
students
fees
payments
settings
system_logs
```

---

## 📂 Project Structure

```text
lib/
│
├── core/
│   ├── database/
│   ├── constants/
│   ├── theme/
│   └── services/
│
├── models/
│
├── providers/
│
├── repositories/
│
├── screens/
│   ├── login/
│   ├── dashboard/
│   ├── students/
│   ├── fees/
│   ├── payments/
│   ├── verification/
│   ├── reports/
│   └── settings/
│
├── widgets/
│
└── main.dart
```

---

## 🚀 Installation

### Requirements

* Windows 10/11
* Flutter 3.x
* Visual Studio 2022

### Clone Repository

```bash
git clone https://github.com/your-username/ptcpay.git

cd ptcpay
```

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run -d windows
```

### Build Release

```bash
flutter build windows
```

---

## 🔑 Default Login

```text
Username: admin
Password: admin123
```

> Change the default password immediately after installation.

---

## 📦 Data Storage

### Database

```text
AppData/Local/PTCPAY/ptcpay.db
```

### Backups

```text
Documents/PTCPAY/Backups/
```

### Receipts

```text
Documents/PTCPAY/Receipts/
```

### Reports

```text
Documents/PTCPAY/Reports/
```

---

## 📋 Development Roadmap

### Phase 1

* Project Foundation

### Phase 2

* Authentication & User Management

### Phase 3

* Student Management

### Phase 4

* PTC Fee Management

### Phase 5

* Payment Management

### Phase 6

* Payment Verification

### Phase 7

* Receipt Printing

### Phase 8

* Reports & Analytics

### Phase 9

* Backup, Restore & Deployment

### Phase 10

* Final Capstone Polish

---

## 🔮 Future Enhancements

### Version 2.0

* Multi-Campus Synchronization
* Super Administrator
* LAN-Based Client Server
* QR Code Verification
* Excel Import & Export

### Version 3.0

* Cloud Synchronization
* Mobile Application
* Student Portal
* SMS Notifications
* Email Notifications

---

## 👨‍💻 Developers

### Group 3

* Florence M. Mayo
* Izel Shyne O. Arana
* Jeffrey P. Galon
* Angela R. Gumata
* Princes Jessica T. Rigo

---

## 🎓 Academic Information

**Palawan State University**

Bachelor of Science in Information Technology

Capstone Project

Academic Year 2025-2026

---

## 📜 License

This project was developed for academic and educational purposes as part of the BSIT Capstone Project requirements.

---

<div align="center">

### PTCPAY v1.0.0

Parent Teacher Council Payment Management System

Made with ❤️ by Group 3

</div>
