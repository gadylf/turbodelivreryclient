import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';
import 'package:turbodeliveryclient/widgets/gradient_text.dart';

import '../models/accompagnement_model.dart';
import '../utils/app_text_styles.dart';

Widget buildAccompagnementSection(
  List<AccompagnementModel> food, {
  required Map<String, int> selectedAccompagnements,
  required Function(String, int) updateSelectedAccompagnements,
}) {
  if (food.isEmpty) return const SizedBox.shrink();

  return StatefulBuilder(builder: (context, setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientText(
          'Ajouter un accompagnement',
          style: AppTextStyles.body(fontWeight: 'bold', size: 'text4'),
        ),
        const SizedBox(height: 10),
        Column(
          children: food.map<Widget>((accompagnement) {
            final quantity = selectedAccompagnements[accompagnement.id] ?? 0;
            final totalPrice = quantity * accompagnement.price;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Libellé et prix unitaire
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          accompagnement.libelle,
                          style: AppTextStyles.body(size: 'text5'),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${accompagnement.price} F CFA',
                          style:
                              AppTextStyles.body(color: AppColors.mediumGrey),
                        ),
                      ],
                    ),
                  ),

                  // Contrôles pour incrémenter/décrémenter
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (quantity > 0) {
                              selectedAccompagnements[accompagnement.id] =
                                  quantity - 1;
                            }
                          });
                        },
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.lightGrey,
                          ),
                          child: const Icon(TablerIcons.minus,
                              size: 15, color: AppColors.white),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$quantity',
                        style: AppTextStyles.body(size: 'text5'),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedAccompagnements[accompagnement.id] =
                                quantity + 1;
                          });
                        },
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.linearGradient,
                          ),
                          child: const Icon(TablerIcons.plus,
                              size: 15, color: AppColors.white),
                        ),
                      ),
                    ],
                  ),

                  // Prix total pour cet accompagnement
                  const SizedBox(width: 10),
                  Text(
                    '$totalPrice F CFA',
                    style: AppTextStyles.body(fontWeight: 'bold'),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  });
}
