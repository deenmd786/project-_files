import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nism_exam_prep/models/note_model.dart';

class NoteViewerScreen extends StatelessWidget {
  final String filePath;
  final String title;

  const NoteViewerScreen({Key? key, required this.filePath, required this.title}) : super(key: key);

  Future<UnitNoteModel> _loadNoteData() async {
    final file = File(filePath);
    final jsonString = await file.readAsString();
    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    
    return UnitNoteModel.fromJson(jsonMap);
  }

  // Premium Theme Color for Notes
  final Color primaryColor = const Color(0xFF10B981); // Emerald Green

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium light slate background
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.3),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade200, height: 1.0),
        ),
      ),
      body: FutureBuilder<UnitNoteModel>(
        future: _loadNoteData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: primaryColor, strokeWidth: 3));
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 60, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text("Error loading notes:\n${snapshot.error}", textAlign: TextAlign.center, style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return Center(child: Text("No note data found.", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)));
          }

          final noteData = snapshot.data!;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- PREMIUM HEADER SECTION ---
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, const Color(0xFF059669)], // Emerald to deep green
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          noteData.course.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Unit ${noteData.unitNumber}", 
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.85))
                      ),
                      const SizedBox(height: 4),
                      Text(
                        noteData.unitName, 
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5, height: 1.2)
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pie_chart_rounded, size: 16, color: primaryColor),
                            const SizedBox(width: 8),
                            Text(
                              "Weightage: ${noteData.weightage}", 
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.w800, fontSize: 13)
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),

                // --- OVERVIEW SECTION ---
                _buildSectionTitle("Overview", Icons.visibility_rounded),
                _buildHighlightBox(noteData.overview, color: Colors.blueAccent.withOpacity(0.05), borderColor: Colors.blueAccent.withOpacity(0.2)),

                // --- CONCEPTS EXPLANATION SECTION ---
                if (noteData.completeConceptExplanation.isNotEmpty) ...[
                  _buildSectionTitle("Detailed Concepts", Icons.account_tree_rounded),
                  ...noteData.completeConceptExplanation.map((concept) => _buildConceptCard(concept)).toList(),
                ],

                // --- IMPORTANT DIFFERENCES SECTION ---
                if (noteData.importantDifferences.isNotEmpty) ...[
                  _buildSectionTitle("Important Differences", Icons.compare_arrows_rounded),
                  ...noteData.importantDifferences.map((diff) => _buildDifferenceCard(diff)).toList(),
                ],

                // --- EXAM AREAS SECTION ---
                if (noteData.frequentlyAskedExamAreas.isNotEmpty) ...[
                  _buildSectionTitle("Frequently Asked Exam Areas", Icons.radar_rounded),
                  _buildHighlightBoxWithBullets(
                    noteData.frequentlyAskedExamAreas, 
                    color: Colors.redAccent.withOpacity(0.05), 
                    borderColor: Colors.redAccent.withOpacity(0.2),
                    iconColor: Colors.redAccent
                  ),
                ],

                // --- QUICK REVISION SECTION ---
                if (noteData.quickRevisionSummary.isNotEmpty) ...[
                  _buildSectionTitle("Quick Revision Summary", Icons.bolt_rounded),
                  _buildHighlightBoxWithBullets(
                    noteData.quickRevisionSummary, 
                    color: Colors.amber.withOpacity(0.05), 
                    borderColor: Colors.amber.withOpacity(0.3),
                    iconColor: Colors.amber.shade700
                  ),
                ],
                
                const SizedBox(height: 40), // Bottom padding
              ],
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // UI HELPER WIDGETS
  // ==========================================

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightBox(String text, {required Color color, required Color borderColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildHighlightBoxWithBullets(List<String> items, {required Color color, required Color borderColor, required Color iconColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: _buildBulletList(items, iconColor: iconColor),
    );
  }

  Widget _buildBulletList(List<String> items, {required Color iconColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Icon(Icons.circle, size: 8, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Builds an interactive, expandable card for each concept
  Widget _buildConceptCard(ConceptExplanation concept) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Theme(
        // Removes the default ugly lines from ExpansionTile
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          iconColor: primaryColor,
          collapsedIconColor: Colors.grey.shade400,
          title: Text(
            concept.concept,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: -0.3),
          ),
          childrenPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(height: 1, color: Colors.grey.shade100, thickness: 1.5),
            const SizedBox(height: 16),
            
            _buildDetailRow("Basic Meaning", concept.basicMeaning),
            _buildDetailRow("Detailed Explanation", concept.detailedExplanation),
            _buildDetailRow("Why it's Important", concept.whyThisIsImportant),
            
            if (concept.formula != "Not Applicable")
              _buildDetailRow("Formula", concept.formula, isHighlight: true, highlightColor: primaryColor.withOpacity(0.05), borderColor: primaryColor.withOpacity(0.2)),
            
            if (concept.formulaExplanation != "Not Applicable")
              _buildDetailRow("Formula Explanation", concept.formulaExplanation),
              
            if (concept.stepByStepCalculationExample != "Not Applicable")
              _buildDetailRow("Example Calculation", concept.stepByStepCalculationExample),
              
            if (concept.realLifeIndianExample.isNotEmpty)
              _buildDetailRow("Real-Life Example", concept.realLifeIndianExample),
              
            if (concept.examTraps.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: Colors.red.shade400),
                  const SizedBox(width: 8),
                  Text("Exam Traps", style: TextStyle(fontWeight: FontWeight.w800, color: Colors.red.shade400, fontSize: 13, letterSpacing: 0.5)),
                ],
              ),
              const SizedBox(height: 12),
              _buildBulletList(concept.examTraps, iconColor: Colors.red.shade400),
              const SizedBox(height: 16),
            ],
            
            if (concept.memoryTrick.isNotEmpty)
              _buildDetailRow("💡 Memory Trick", concept.memoryTrick, isHighlight: true, highlightColor: Colors.purple.withOpacity(0.05), borderColor: Colors.purple.withOpacity(0.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildDifferenceCard(ImportantDifference diff) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.deepOrange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Text("VS", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.deepOrange, fontSize: 12)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    diff.differenceBetween,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: -0.3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            diff.clearExplanation,
            style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String title, String content, {bool isHighlight = false, Color? highlightColor, Color? borderColor}) {
    if (content.isEmpty) return const SizedBox.shrink();

    Widget textWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w800, color: Colors.blueGrey.shade400, fontSize: 12, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        Text(content, style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
      ],
    );

    if (isHighlight) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlightColor ?? Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor ?? Colors.transparent)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w800, color: Colors.blueGrey.shade600, fontSize: 12, letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Text(content, style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade900, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return textWidget;
  }
}