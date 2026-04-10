# ABL Business Entity Architecture Pattern

## Overview

The Business Entity pattern provides a standardized, maintainable approach to data access in OpenEdge ABL applications. It separates UI logic from database operations through a layered architecture that promotes reusability, testability, and consistency.

## Architecture Layers

### 1. UI Layer (Windows/Forms)
- **Responsibility**: User interaction and presentation
- **Access**: Never directly accesses database tables
- **Communication**: Calls Business Entity methods with datasets

### 2. Business Entity Layer
- **Responsibility**: Data access, business rules, validation
- **Inheritance**: Extends `OpenEdge.BusinessLogic.BusinessEntity`
- **Management**: Instantiated through EntityFactory (singleton pattern)

### 3. Database Layer
- **Responsibility**: Persistent storage
- **Access**: Only through data-sources attached to business entities

## Key Components

### EntityFactory (Singleton Pattern)

Centralized management of business entity lifecycle using the singleton pattern to prevent memory waste and enable centralized cleanup.

### Dataset Definition (.i Include Files)

Defines temp-tables and datasets for data transfer with BEFORE-TABLE for change tracking.

### Business Entity Class

Encapsulates all data operations for a specific entity, inheriting from BusinessEntity with proper data-source configuration.

## Standard CRUD Operations

### Read (Query Operations)

Use OUTPUT DATASET (not BY-REFERENCE) with parent's ReadData() method.

### Create Operations

Caller populates temp-table, entity persists to database.

### Update Operations

Enable TRACKING-CHANGES on temp-table before modifications, validate before saving.

### Delete Operations

Mark record for deletion in temp-table, entity executes database delete.

## Validation Pattern

Validate before Create/Update operations, return specific error messages for UI display.

## Common Pitfalls

1. Using BY-REFERENCE on OUTPUT DATASET for Read Operations
2. Forgetting Change Tracking for Updates
3. Missing Data-Source to ProDataSource Assignment
4. Direct Database Access from UI
5. Not Using Named Buffers

## Benefits

- **Maintainability**: Centralized data access logic
- **Reusability**: Business entities shared across UI components
- **Testability**: Business logic isolated from UI
- **Consistency**: Standard patterns across application
- **Scalability**: Easy to add new entities

## References

- OpenEdge Documentation: Business Entity Class
- Project Examples: `src/business/CustomerEntity.cls`, `src/business/EntityFactory.cls`
