class UnitNoteModel {
  final String course;
  final int unitNumber;
  final String unitName;
  final String weightage;
  final String overview;
  final List<ConceptExplanation> completeConceptExplanation;
  final List<ImportantDifference> importantDifferences;
  final List<String> frequentlyAskedExamAreas;
  final List<String> quickRevisionSummary;

  UnitNoteModel({
    required this.course,
    required this.unitNumber,
    required this.unitName,
    required this.weightage,
    required this.overview,
    required this.completeConceptExplanation,
    required this.importantDifferences,
    required this.frequentlyAskedExamAreas,
    required this.quickRevisionSummary,
  });

  factory UnitNoteModel.fromJson(Map<String, dynamic> json) {
    return UnitNoteModel(
      course: json['course'] ?? "Unknown Course",
      unitNumber: json['unit_number'] ?? 0,
      unitName: json['unit_name'] ?? "Untitled Unit",
      weightage: json['weightage'] ?? "0%",
      overview: json['overview'] ?? "",
      
      completeConceptExplanation: (json['complete_concept_explanation'] as List<dynamic>?)
              ?.map((e) => ConceptExplanation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
          
      importantDifferences: (json['important_differences'] as List<dynamic>?)
              ?.map((e) => ImportantDifference.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
          
      frequentlyAskedExamAreas: (json['frequently_asked_exam_areas'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
          
      quickRevisionSummary: (json['quick_revision_summary'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class ConceptExplanation {
  final String concept;
  final String basicMeaning;
  final String detailedExplanation;
  final String whyThisIsImportant;
  final String formula;
  final String formulaExplanation;
  final String stepByStepCalculationExample;
  final String realLifeIndianExample;
  final List<String> examTraps;
  final String memoryTrick;

  ConceptExplanation({
    required this.concept,
    required this.basicMeaning,
    required this.detailedExplanation,
    required this.whyThisIsImportant,
    required this.formula,
    required this.formulaExplanation,
    required this.stepByStepCalculationExample,
    required this.realLifeIndianExample,
    required this.examTraps,
    required this.memoryTrick,
  });

  factory ConceptExplanation.fromJson(Map<String, dynamic> json) {
    return ConceptExplanation(
      concept: json['concept'] ?? "",
      basicMeaning: json['basic_meaning'] ?? "",
      detailedExplanation: json['detailed_explanation'] ?? "",
      whyThisIsImportant: json['why_this_is_important'] ?? "",
      formula: json['formula'] ?? "Not Applicable",
      formulaExplanation: json['formula_explanation'] ?? "Not Applicable",
      stepByStepCalculationExample: json['step_by_step_calculation_example'] ?? "Not Applicable",
      realLifeIndianExample: json['real_life_indian_example'] ?? "",
      
      examTraps: (json['exam_traps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
          
      memoryTrick: json['memory_trick'] ?? "",
    );
  }
}

class ImportantDifference {
  final String differenceBetween;
  final String clearExplanation;

  ImportantDifference({
    required this.differenceBetween,
    required this.clearExplanation,
  });

  factory ImportantDifference.fromJson(Map<String, dynamic> json) {
    return ImportantDifference(
      differenceBetween: json['difference_between'] ?? "",
      clearExplanation: json['clear_explanation'] ?? "",
    );
  }
}