import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';

class AcademyTab extends StatefulWidget {
  const AcademyTab({super.key});

  @override
  State<AcademyTab> createState() => _AcademyTabState();
}

class _AcademyTabState extends State<AcademyTab> {
  String _selectedCategory = 'ALL';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _academyItems = [
    {
      'title': 'Basics of Stock Market',
      'category': 'BASICS',
      'level': 'Beginner',
      'description': 'Understand how equities, stock exchanges (NSE/BSE), order books, and market capitalization work.',
      'content': 'A stock exchange is a marketplace where buyers and sellers trade shares of publicly listed companies. Stock prices fluctuate based on supply and demand, company performance, macroeconomic indicators, and investor sentiment.'
    },
    {
      'title': 'RSI (Relative Strength Index)',
      'category': 'TECHNICAL',
      'level': 'Intermediate',
      'description': 'Learn how momentum oscillators identify overbought (>70) and oversold (<30) conditions.',
      'content': 'RSI measures the speed and magnitude of recent price changes to evaluate overbought or oversold conditions. Values above 70 indicate a potential pull-back (overbought), while values below 30 suggest a potential reversal upwards (oversold).'
    },
    {
      'title': 'Risk Management & Position Sizing',
      'category': 'RISK',
      'level': 'Essential',
      'description': 'Master the 1-2% risk per trade rule and calculate appropriate position sizes to protect capital.',
      'content': 'Never risk more than 1-2% of total wallet capital on a single trade. Always set strict stop-loss targets before entering a position to prevent catastrophic portfolio drawdowns.'
    },
    {
      'title': 'Order Types: Limit vs Market',
      'category': 'BASICS',
      'level': 'Beginner',
      'description': 'Difference between instant Market execution and price-trigger Limit orders.',
      'content': 'Market Orders execute immediately at the best current available price. Limit Orders execute only at your specified target price or better, ensuring price precision.'
    },
    {
      'title': 'Moving Averages (SMA & EMA)',
      'category': 'TECHNICAL',
      'level': 'Intermediate',
      'description': 'Smooth price data over specific timeframes (50-day, 200-day) to identify long-term trend direction.',
      'content': 'Simple Moving Average (SMA) calculates average closing price over a set period. Exponential Moving Average (EMA) applies more weight to recent prices, reacting faster to sudden trend shifts.'
    },
    {
      'title': 'P/E Ratio & Valuation',
      'category': 'GLOSSARY',
      'level': 'Beginner',
      'description': 'Price-to-Earnings ratio evaluates if a stock is overvalued or undervalued relative to earnings.',
      'content': 'The P/E ratio is calculated by dividing current stock price by earnings per share (EPS). A lower P/E relative to industry peers may indicate undervaluation.'
    },
    {
      'title': 'Candlestick Patterns',
      'category': 'TECHNICAL',
      'level': 'Advanced',
      'description': 'Recognize Bullish Engulfing, Hammer, Doji, and Head & Shoulders price action signals.',
      'content': 'Japanese candlestick charts display Open, High, Low, and Close prices for a given timeframe. Patterns like Doji reflect market indecision, while Engulfing patterns signal strong directional momentum.'
    },
    {
      'title': 'Diversification Strategy',
      'category': 'RISK',
      'level': 'Intermediate',
      'description': 'Allocate capital across non-correlated sectors (IT, Energy, Financials) to minimize sector-specific risk.',
      'content': 'Diversification involves spreading investments across different sectors and asset classes. When one sector underperforms, gains in another sector help stabilize overall portfolio value.'
    },
  ];

  List<Map<String, String>> get _filteredItems {
    return _academyItems.where((item) {
      final matchesCategory = _selectedCategory == 'ALL' || item['category'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item['title']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item['description']!.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _showLessonDialog(Map<String, String> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.school, color: AppColors.gainGreen, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item['title']!,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gainGreen.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${item['category']} • ${item['level']}',
                style: const TextStyle(color: AppColors.gainGreen, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              item['content']!,
              style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it!', style: TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String catKey) {
    final isSelected = _selectedCategory == catKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = catKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gainGreen : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.gainGreen : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.menu_book, color: AppColors.gainGreen, size: 20),
            const SizedBox(width: 8),
            Text(
              'Trading Academy',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search academy topics, indicators & terms...',
                hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.gainGreen),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryChip('All Topics', 'ALL'),
                  _buildCategoryChip('Basics', 'BASICS'),
                  _buildCategoryChip('Technical', 'TECHNICAL'),
                  _buildCategoryChip('Risk Mgmt', 'RISK'),
                  _buildCategoryChip('Glossary', 'GLOSSARY'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Lesson Cards List
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No lessons found matching "$_searchQuery"',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          color: AppColors.surface,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.white.withOpacity(0.04)),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _showLessonDialog(item),
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.gainGreen.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          item['category']!,
                                          style: const TextStyle(
                                            color: AppColors.gainGreen,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item['level']!,
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item['title']!,
                                    style: GoogleFonts.inter(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['description']!,
                                    style: GoogleFonts.inter(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
