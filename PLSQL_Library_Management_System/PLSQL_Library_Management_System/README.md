# PL/SQL Library Management System (Enterprise Edition)

A professional-grade Oracle PL/SQL database project designed for managing library operations including inventory tracking, member management, loan processing, and automated fine systems.

## Project Structure
- `/schema/`: Contains table definitions, constraints, and sequences.
- `/packages/`: Encapsulated business logic (Specification and Body).
- `/triggers/`: Automated business rules (e.g., auto-suspension).
- `/scripts/`: Sample data and test scenarios.

## Features
1. **Concurrency Control**: Uses `FOR UPDATE` locks to ensure data integrity during simultaneous transactions.
2. **Modular Logic**: All business rules are centralized in a PL/SQL Package.
3. **Automated Fines**: Triggers monitor unpaid fines and update member eligibility automatically.
4. **Renewal System**: Built-in logic to handle book renewals with limits.

## How to Deploy
1. Run `schema/tables.sql` to create the database structure.
2. Run `packages/pkg_library_spec.sql` followed by `packages/pkg_library_body.sql`.
3. Run `triggers/trg_library_ops.sql`.
4. (Optional) Run `scripts/seed_data.sql` to populate the system with test data.

## Key APIs
- `pkg_library_mgmt.register_member(...)`: Onboards new users.
- `pkg_library_mgmt.borrow_book(...)`: Validates inventory and user status before issuing.
- `pkg_library_mgmt.return_book(...)`: Closes loans and calculates fines.
