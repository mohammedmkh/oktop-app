import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';
import 'package:oktop_app/features/home/presentation/widgets/home_sections/home_app_bar_section.dart';
import 'package:oktop_app/features/home/presentation/widgets/period_details_section.dart';
import 'package:oktop_app/features/home/presentation/widgets/period_wars_section.dart';
import 'package:oktop_app/features/home/presentation/widgets/recommendation_section.dart';
import 'package:oktop_app/features/home/presentation/widgets/trending_section.dart';
import 'package:flutter/material.dart';

class HistoricalPeriodsDetailsView extends StatelessWidget {
  const HistoricalPeriodsDetailsView({super.key, required this.model});
  final HistoricalPeriodEntity model;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: HomeAppBarSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 7)),
          SliverToBoxAdapter(
              child: PeriodDetailsSection(
            periodName: model.name,
            description: model.discription,
            imageUrl: model.image,
          )),
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
          SliverToBoxAdapter(
              child: PeriodWarsSection(
            warsList: model.wars,
          )),
           SliverToBoxAdapter(child: RecommendationsSection(name: model.name,)),
          const SliverToBoxAdapter(child: TrendingSection()),
        ],
      ),
    ));
  }
}


