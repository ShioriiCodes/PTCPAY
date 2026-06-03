# PTCPAY

## Parent Teacher Council Payment Management System

PTCPAY is a desktop-based Parent Teacher Council (PTC) Payment Management System developed for Palawan State University – Occidental Cluster 3. The system aims to improve the efficiency, accuracy, security, and organization of PTC payment recording, tracking, verification, and reporting through a centralized offline desktop application.

This project was developed as a Capstone Project in partial fulfillment of the requirements for the degree of Bachelor of Science in Information Technology.

---

## Project Information

### Project Title

**PTCPAY: A Desktop-Based Parent Teacher Council Payment Management System for Palawan State University – Occidental Cluster 3**

### Institution

Palawan State University

### Cluster Coverage

* Quezon Campus
* Narra Campus
* Rizal Campus

### Academic Program

Bachelor of Science in Information Technology (BSIT)

### Academic Year

2025 – 2026

---

## Project Overview

The current process of recording and managing Parent Teacher Council payments relies heavily on manual record-keeping and physical receipts. This often results in:

* Lost or damaged records
* Duplicate entries
* Time-consuming payment verification
* Delayed report generation
* Difficulty tracking student payment status

PTCPAY provides a desktop-based solution that digitizes the payment management process while maintaining offline functionality.

---

## Key Features

### Authentication & User Management

* User Login
* Logout
* Password Management
* Role-Based Access Control
* User Management

### Student Management

* Add Student
* Edit Student
* Search Student
* Student Profile Management
* Student Status Monitoring

### PTC Fee Management

* Academic Year Configuration
* PTC Fee Setup
* Active Fee Management
* Fee History

### Payment Management

* Record Payments
* Transaction History
* Automatic Receipt Number Generation
* Duplicate Payment Prevention

### Payment Verification

* Verify Student Payment Status
* Payment History Lookup
* Active Academic Year Verification

### Receipt Printing

* PDF Receipt Generation
* Print Preview
* Direct Printing
* Receipt Reprinting

### Reports & Analytics

* Paid Students Report
* Unpaid Students Report
* Daily Collection Report
* Monthly Collection Report
* Academic Year Summary
* PDF Export
* Report Printing

### Backup & Restore

* Database Backup
* Database Restore
* Backup History
* Database Statistics

### System Administration

* Application Settings
* Receipt Settings
* Security Settings
* System Logs
* User Activity Monitoring

---

## Technology Stack

### Frontend

* Flutter Desktop

### Database

* SQLite

### State Management

* Provider

### PDF Generation

* pdf package

### Printing

* printing package

### Development Language

* Dart

---

## System Architecture

```text
Flutter Desktop Application
            │
            ▼
      SQLite Database
            │
            ▼
    Payment Management
            │
            ▼
 Reports & Receipt System
```

---

## User Roles

### Campus Administrator

Responsibilities:

* Manage Students
* Manage Users
* Configure PTC Fees
* Record Payments
* Generate Reports
* Backup & Restore Database
* Manage System Settings

### PTC Officer / Cashier

Responsibilities:

* Record Payments
* Verify Payments
* Print Receipts
* View Reports

Restrictions:

* Cannot manage users
* Cannot access system settings
* Cannot restore database

---

## Database Tables

### users

Stores system user accounts.

### students

Stores student records.

### fees

Stores PTC fee configurations.

### payments

Stores payment transactions.

### settings

Stores application configurations.

### system_logs

Stores audit and activity logs.

---

## Installation

### Requirements

* Windows 10 or later
* 4GB RAM or higher
* 500MB Available Storage

### Install

1. Download PTCPAY Installer
2. Run PTCPAY_Setup.exe
3. Follow installation wizard
4. Launch PTCPAY

No additional software installation is required.

No database setup is required.

No internet connection is required.

---

## Default Login

Username:

```text
admin
```

Password:

```text
admin123
```

> Change the default password immediately after first login.

---

## Backup Location

```text
Documents/PTCPAY/Backups/
```

---

## Receipt Location

```text
Documents/PTCPAY/Receipts/
```

---

## Report Location

```text
Documents/PTCPAY/Reports/
```

---

## Development Roadmap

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

* Final Capstone Polish & Defense Preparation

---

## Future Enhancements

### Version 2.0

* Multi-Campus Synchronization
* LAN-Based Client Server Setup
* QR Code Verification
* Excel Import/Export
* Audit Trail Improvements

### Version 3.0

* Cloud Synchronization
* Mobile Companion Application
* Student Portal
* SMS Notifications
* Email Notifications

---

## Developers

### Group 3

* Florence M. Mayo
* Izel Shyne O. Arana
* Jeffrey P. Galon
* Angela R. Gumata
* Princes Jessica T. Rigo

---

## License

This project was developed for academic and educational purposes as a Capstone Project of Palawan State University.

All rights reserved © 2026.

---

## Version

```text
PTCPAY v1.0.0
```

Desktop-Based Parent Teacher Council Payment Management System for Palawan State University – Occidental Cluster 3.
