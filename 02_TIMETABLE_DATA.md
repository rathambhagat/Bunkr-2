# 02_TIMETABLE_DATA.md - Parsed Timetable Data

## 1. Instructions for the AI Agent
Use this exact data structure to populate the Hive database on the first app launch.
Create a `Subject` object for every unique subject name listed in the "Subjects Master List" below.
Create `TimetableSlot` objects for every day based on the "Weekly Schedule Map".
CRITICAL: Period 3 is ALWAYS Recess (except Friday where it is shifted to Period 4 as per raw data). If a day has fewer than 8 periods, pad the missing periods with `null` or mark them as "Free". Do not create timetable slots for "Free" periods.

## 2. Subjects Master List
### Create these exact subjects in the `subjects_box`. Notice how Theory and Labs are strictly separated.
[
  {"id": "sub_mdm", "name": "MDM", "type": "theory"},
  {"id": "sub_pe2", "name": "PE-2", "type": "theory"},
  {"id": "sub_pe2_lab", "name": "Lab: PE-2", "type": "lab"},
  {"id": "sub_pe3", "name": "PE-3", "type": "theory"},
  {"id": "sub_pe3_lab", "name": "Lab: PE-3", "type": "lab"},
  {"id": "sub_nlp", "name": "NLP", "type": "theory"},
  {"id": "sub_nlp_lab", "name": "Lab: NLP", "type": "lab"},
  {"id": "sub_cv", "name": "CV", "type": "theory"},
  {"id": "sub_cv_lab", "name": "Lab: CV", "type": "lab"},
  {"id": "sub_dtrm", "name": "DTRM", "type": "theory"},
  {"id": "sub_cc_lab", "name": "Lab: CC", "type": "lab"},
  {"id": "sub_project", "name": "PROJECT", "type": "project"},
  {"id": "sub_library", "name": "LIBRARY", "type": "library"},
  {"id": "sub_sports", "name": "SPORTS", "type": "sports"}
]

## 3. Weekly Schedule Map (6th Sem AIDS B - Batch B3)
### Map these to the `timetable_box`.
(Note: Period 0 is 9:00 AM. Period 3 is normally 12:00 PM Recess, except Friday where it is shifted to Period 4. If a cell is empty in the original Excel, it is marked as `null` here).
{
   "monday": [
     {"period": 0, "subjectId": "sub_mdm", "room": "ET-406"},
     {"period": 1, "subjectId": "sub_pe2", "room": "EL-203"},
     {"period": 2, "subjectId": "sub_pe3", "room": "ET-308"},
     {"period": 3, "isRecess": true},
     {"period": 4, "subjectId": "sub_library", "room": "LIBRARY"},
     {"period": 5, "subjectId": "sub_nlp", "room": "ET-303"},
     {"period": 6, "subjectId": "sub_cc_lab", "room": "AIDS-LAB-3"},
     {"period": 7, "subjectId": "sub_cc_lab", "room": "AIDS-LAB-3"}
   ],
   "tuesday": [
     {"period": 0, "subjectId": "sub_mdm", "room": "ET-406"},
     {"period": 1, "subjectId": "sub_pe2_lab", "room": "AIDS-LAB-5"},
     {"period": 2, "subjectId": "sub_pe2_lab", "room": "AIDS-LAB-5"},
     {"period": 3, "isRecess": true},
     {"period": 4, "subjectId": "sub_cc_lab", "room": "CSE-IOT-LAB-1"},
     {"period": 5, "subjectId": "sub_cc_lab", "room": "CSE-IOT-LAB-1"},
     {"period": 6, "subjectId": "sub_nlp", "room": "ET-303"},
     {"period": 7, "subjectId": "sub_cv", "room": "ET-303"}
   ],
   "wednesday": [
     {"period": 0, "subjectId": null}, 
     {"period": 1, "subjectId": "sub_mdm", "room": "ET-406"},
     {"period": 2, "subjectId": "sub_pe2", "room": "ET-316"},
     {"period": 3, "isRecess": true},
     {"period": 4, "subjectId": "sub_cv", "room": "ET-303"},
     {"period": 5, "subjectId": "sub_dtrm", "room": "ET-303"},
     {"period": 6, "subjectId": "sub_nlp_lab", "room": "AIDS-LAB-2"},
     {"period": 7, "subjectId": "sub_nlp_lab", "room": "AIDS-LAB-2"}
   ],
   "thursday": [
     {"period": 0, "subjectId": "sub_mdm", "room": "ET-406"},
     {"period": 1, "subjectId": "sub_pe3_lab", "room": "AIDS-LAB-3"},
     {"period": 2, "subjectId": "sub_pe3_lab", "room": "AIDS-LAB-3"},
     {"period": 3, "isRecess": true},
     {"period": 4, "subjectId": "sub_cv_lab", "room": "AIDS-LAB-2"},
     {"period": 5, "subjectId": "sub_cv_lab", "room": "AIDS-LAB-2"},
     {"period": 6, "subjectId": "sub_pe3", "room": "ET-308"},
     {"period": 7, "subjectId": "sub_project", "room": "PROJECT PHASE"}
   ],
   "friday": [
     {"period": 0, "subjectId": null},
     {"period": 1, "subjectId": "sub_project", "room": "PROJECT PHASE"},
     {"period": 2, "subjectId": "sub_dtrm", "room": "ET-303"},
     {"period": 3, "subjectId": "sub_cv", "room": "ET-303"}, 
     {"period": 4, "isRecess": true}, 
     {"period": 5, "subjectId": "sub_pe2", "room": "CT-LAB-4"},
     {"period": 6, "subjectId": "sub_nlp", "room": "ET-303"},
     {"period": 7, "subjectId": "sub_sports", "room": "SPORTS"}
   ],
   "saturday": [
     {"period": 0, "subjectId": "sub_nlp", "room": "ET-303"},
     {"period": 1, "subjectId": "sub_pe2", "room": "ET-406"},
     {"period": 2, "subjectId": "sub_cv", "room": "ET-303"},
     {"period": 3, "isRecess": true},
     {"period": 4, "subjectId": "sub_dtrm", "room": "ET-303"},
     {"period": 5, "subjectId": "sub_pe3", "room": "ET-308"},
     {"period": 6, "subjectId": null},
     {"period": 7, "subjectId": null}
   ]
}