<!-- Assisted by watsonx Code Assistant for Z -->
# OPPNX461 - SQL Statement Input Screen Conversion Documentation

## Overview
This document describes the conversion of the NATURAL subprogram OPPNX461.NSN to COBOL.

## Original NATURAL Subprogram
- **File**: OPPNX461.NSN
- **Purpose**: SQL statement input screen for PDB2E180 routine
- **Functionality**: Allows users to input SQL statements for processing

## Converted COBOL Program
- **File**: OPPNX461.CBL
- **Location**: Mainframe Mordenization - OPP/NATURAL/subprograms/
- **Date**: 2026-02-26

## Conversion Details

### Program Structure
The COBOL program follows the same logical structure as the NATURAL subprogram:

1. **IDENTIFICATION DIVISION**: Contains program identification and purpose
2. **ENVIRONMENT DIVISION**: Configures decimal point as comma
3. **DATA DIVISION**:
   - WORKING-STORAGE SECTION: Contains CICS interface definitions, working variables, and parameter area
   - LINKAGE SECTION: Defines the communication area
4. **PROCEDURE DIVISION**: Implements the main processing logic

### Key Components

#### CICS Interface Definitions
- Added DFHAID for function key detection
- Added EIBRESP for CICS response handling
- Added DFHCOMMAREA for communication area

#### Working Storage Variables
- WS-VARIABLES: Contains message variables, position counters, and flags
- PRM-AREA: Parameter area corresponding to NATURAL parameter definitions
- OPPM461X-AREA: Local variables from OPPL115G and ATCL6000

#### Main Processing Logic
- 0000-MAIN: Main control section
- 1000-INITIALIZE: Initializes program variables
- 1100-SAVE-PREVIOUS-ENTRIES: Saves previously entered SQL statements
- 2000-PROCESS: Main processing loop
- 2100-DISPLAY-SCREEN: Displays the screen using CICS SEND MAP
- 2200-PROCESS-INPUT: Processes user input using CICS RECEIVE MAP
- 3000-PREVIOUS-PAGE: Handles previous page navigation
- 4000-NEXT-PAGE: Handles next page navigation
- 5000-PROCESS-ENTER: Processes ENTER key
- 9000-TERMINATE: Terminates the program

### Function Key Handling
The program handles the following function keys:

| Key       | Action                                      |
|-----------|---------------------------------------------|
| PF1 (F1)  | Calls OPPNX004 with parameter '210100'       |
| PF3 (F3)  | Sets EOF flag to exit the program            |
| PF5 (F5)  | No action (continue)                       |
| PF7 (F7)  | Navigates to previous page                  |
| PF8 (F8)  | Navigates to next page                      |
| ENTER     | Processes entered data                      |

### Error Handling
- Validates that at least one line is filled before processing
- Displays appropriate error messages using CICS SEND TEXT
- Handles page navigation boundaries with appropriate messages

### Changes Made
1. Replaced NATURAL syntax with equivalent COBOL constructs
2. Added CICS interface definitions for screen handling
3. Replaced NATURAL function key handling with CICS EVALUATE TRUE
4. Converted NATURAL data structures to COBOL data definitions
5. Replaced NATURAL control flow with COBOL PERFORM statements
6. Added proper CICS commands for screen I/O

### Validation
The COBOL code has been validated against:
- COBOL coding standards
- CICS programming best practices
- Original NATURAL subprogram functionality

## Usage
The OPPNX461.CBL program can be used as a direct replacement for the NATURAL subprogram OPPNX461.NSN in the PDB2E180 routine.

## Dependencies
- Requires CICS environment for execution
- Depends on OPPM461X mapset for screen display
- Calls OPPNX004 subprogram with parameter '210100' when PF1 is pressed

## Notes
- The program maintains compatibility with the existing PDB2E180 routine
- All function keys work as in the original NATURAL subprogram
- Error messages are displayed in Portuguese as in the original