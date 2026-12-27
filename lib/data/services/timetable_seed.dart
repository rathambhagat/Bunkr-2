import '../models/enums.dart';
import '../models/subject.dart';

class SlotSeed {
  final int period;
  final String? subjectId;
  final String room;
  final bool isRecess;

  const SlotSeed({
    required this.period,
    this.subjectId,
    this.room = '',
    this.isRecess = false,
  });
}

class TimetableSeed {
  const TimetableSeed._();

  static const List<Subject> subjects = <Subject>[
    Subject(id: 'sub_mdm', name: 'MDM', type: SubjectType.theory),
    Subject(id: 'sub_pe2', name: 'PE-2', type: SubjectType.theory),
    Subject(id: 'sub_pe2_lab', name: 'Lab: PE-2', type: SubjectType.lab),
    Subject(id: 'sub_pe3', name: 'PE-3', type: SubjectType.theory),
    Subject(id: 'sub_pe3_lab', name: 'Lab: PE-3', type: SubjectType.lab),
    Subject(id: 'sub_nlp', name: 'NLP', type: SubjectType.theory),
    Subject(id: 'sub_nlp_lab', name: 'Lab: NLP', type: SubjectType.lab),
    Subject(id: 'sub_cv', name: 'CV', type: SubjectType.theory),
    Subject(id: 'sub_cv_lab', name: 'Lab: CV', type: SubjectType.lab),
    Subject(id: 'sub_dtrm', name: 'DTRM', type: SubjectType.theory),
    Subject(id: 'sub_cc_lab', name: 'Lab: CC', type: SubjectType.lab),
    Subject(id: 'sub_project', name: 'PROJECT', type: SubjectType.project),
    Subject(id: 'sub_library', name: 'LIBRARY', type: SubjectType.library),
    Subject(id: 'sub_sports', name: 'SPORTS', type: SubjectType.sports),
  ];

  static const Map<DayOfWeek, List<SlotSeed>> schedule =
      <DayOfWeek, List<SlotSeed>>{
    DayOfWeek.monday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: 'sub_mdm', room: 'ET-406'),
      SlotSeed(period: 1, subjectId: 'sub_pe2', room: 'EL-203'),
      SlotSeed(period: 2, subjectId: 'sub_pe3', room: 'ET-308'),
      SlotSeed(period: 3, isRecess: true),
      SlotSeed(period: 4, subjectId: 'sub_library', room: 'ET-303'),
      SlotSeed(period: 5, subjectId: 'sub_nlp', room: 'ET-303'),
      SlotSeed(period: 6, subjectId: 'sub_cc_lab', room: 'AIDS-LAB-3'),
      SlotSeed(period: 7, subjectId: 'sub_cc_lab', room: 'AIDS-LAB-3'),
    ],
    DayOfWeek.tuesday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: 'sub_mdm', room: 'ET-406'),
      SlotSeed(period: 1, subjectId: 'sub_pe2_lab', room: 'AIDS-LAB-5'),
      SlotSeed(period: 2, subjectId: 'sub_pe2_lab', room: 'AIDS-LAB-5'),
      SlotSeed(period: 3, isRecess: true),
      SlotSeed(period: 4, subjectId: 'sub_cc_lab', room: 'CSE-IOT-LAB-1'),
      SlotSeed(period: 5, subjectId: 'sub_cc_lab', room: 'CSE-IOT-LAB-1'),
      SlotSeed(period: 6, subjectId: 'sub_nlp', room: 'ET-303'),
      SlotSeed(period: 7, subjectId: 'sub_cv', room: 'ET-303'),
    ],
    DayOfWeek.wednesday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: null),
      SlotSeed(period: 1, subjectId: 'sub_mdm', room: 'ET-406'),
      SlotSeed(period: 2, subjectId: 'sub_pe2', room: 'EL-203'),
      SlotSeed(period: 3, isRecess: true),
      SlotSeed(period: 4, subjectId: 'sub_cv', room: 'ET-303'),
      SlotSeed(period: 5, subjectId: 'sub_dtrm', room: 'ET-303'),
      SlotSeed(period: 6, subjectId: 'sub_nlp_lab', room: 'AIDS-LAB-2'),
      SlotSeed(period: 7, subjectId: 'sub_nlp_lab', room: 'AIDS-LAB-2'),
    ],
    DayOfWeek.thursday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: null),
      SlotSeed(period: 1, subjectId: 'sub_pe3_lab', room: 'AIDS-LAB-3'),
      SlotSeed(period: 2, subjectId: 'sub_pe3_lab', room: 'AIDS-LAB-3'),
      SlotSeed(period: 3, isRecess: true),
      SlotSeed(period: 4, subjectId: 'sub_cv_lab', room: 'AIDS-LAB-2'),
      SlotSeed(period: 5, subjectId: 'sub_cv_lab', room: 'AIDS-LAB-2'),
      SlotSeed(period: 6, subjectId: 'sub_pe3', room: 'ET-308'),
      SlotSeed(period: 7, subjectId: 'sub_project', room: 'PROJECT PHASE'),
    ],
    DayOfWeek.friday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: null),
      SlotSeed(period: 1, subjectId: 'sub_project', room: 'PROJECT PHASE'),
      SlotSeed(period: 2, subjectId: 'sub_dtrm', room: 'ET-303'),
      SlotSeed(period: 3, subjectId: 'sub_cv', room: 'ET-303'),
      SlotSeed(period: 4, isRecess: true),
      SlotSeed(period: 5, subjectId: 'sub_pe2', room: 'CT-LAB-4'),
      SlotSeed(period: 6, subjectId: 'sub_nlp', room: 'ET-303'),
      SlotSeed(period: 7, subjectId: 'sub_sports', room: 'SPORTS'),
    ],
    DayOfWeek.saturday: <SlotSeed>[
      SlotSeed(period: 0, subjectId: 'sub_nlp', room: 'ET-303'),
      SlotSeed(period: 1, subjectId: 'sub_pe2', room: 'ET-406'),
      SlotSeed(period: 2, subjectId: 'sub_cv', room: 'ET-303'),
      SlotSeed(period: 3, isRecess: true),
      SlotSeed(period: 4, subjectId: 'sub_dtrm', room: 'ET-303'),
      SlotSeed(period: 5, subjectId: 'sub_pe3', room: 'ET-308'),
      SlotSeed(period: 6, subjectId: null),
      SlotSeed(period: 7, subjectId: null),
    ],
  };
}
