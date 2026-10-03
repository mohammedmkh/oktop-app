import 'package:oktop_app/core/utils/app_strings.dart';
import 'package:oktop_app/core/widgets/custom_header_text.dart';
import 'package:oktop_app/features/home/presentation/widgets/custom_category_list_view.dart';
import 'package:flutter/material.dart';

class RecommendationsSection extends StatelessWidget {
  const RecommendationsSection({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomHeaderText(text: "$name ${AppStrings.wars}"),
        const SizedBox(height: 16),
        const CustomCategoryListView(),
        const SizedBox(height: 32),
      ],
    );
  }
}
