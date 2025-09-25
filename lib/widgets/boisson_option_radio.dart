import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/models/boisson_plat_model.dart';
import 'package:turbodeliveryclient/utils/app_text_styles.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';

class BoissonOptionRadio extends StatelessWidget {
  final List<BoissonPlatModel> optionValeurs;
  final Map<String, int> selectedBoissons; // Quantités sélectionnées
  final Function(String, int)
      updateSelectedBoissons; // Mise à jour des quantités

  const BoissonOptionRadio({
    Key? key,
    required this.optionValeurs,
    required this.selectedBoissons,
    required this.updateSelectedBoissons,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...optionValeurs.map((boisson) {
          final quantity = selectedBoissons[boisson.id] ?? 0;
          final totalPrice = quantity * boisson.price;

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
                        boisson.libelle,
                        style: AppTextStyles.body(size: 'text5'),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${boisson.price} F CFA',
                        style: AppTextStyles.body(color: AppColors.mediumGrey),
                      ),
                    ],
                  ),
                ),

                // Contrôles pour incrémenter/décrémenter
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (quantity > 0) {
                          updateSelectedBoissons(boisson.id, quantity - 1);
                        }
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
                        updateSelectedBoissons(boisson.id, quantity + 1);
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

                // Prix total pour cette boisson
                const SizedBox(width: 10),
                Text(
                  '$totalPrice F CFA',
                  style: AppTextStyles.body(fontWeight: 'bold'),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
