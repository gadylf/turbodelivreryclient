import 'package:flutter/material.dart';
import 'package:turbodeliveryclient/models/option_plat_model.dart';
import 'package:turbodeliveryclient/utils/app_text_styles.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';
import 'package:turbodeliveryclient/utils/snackbar_utils.dart';
import 'package:turbodeliveryclient/widgets/gradient_text.dart';

Widget buildOptionSelector(
  OptionPlatModel option, {
  required Function(String, String?) updateSelectedOption,
  required Function(String, List<String>) updateSelectedOptionsList,
  required Map<String, String?> selectedOptions, // Ajout ici
  required Map<String, List<String>> selectedOptionsList, // Ajout
}) {
  return StatefulBuilder(builder: (context, setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre de l'option
        GradientText(
          option.libelle,
          style: AppTextStyles.body(fontWeight: 'bold', size: 'text4'),
        ),
        const SizedBox(height: 10),

        // Gestion des options en fonction de maxSelection
        option.maxSelection == 1
            ? Column(
                children: option.optionValeurs.map<Widget>((optionValeur) {
                  return RadioListTile<String>(
                    activeColor: AppColors.primaryRed,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      optionValeur.valeur,
                      style: AppTextStyles.body(size: 'text5'),
                    ),
                    subtitle: Text(
                      '${optionValeur.prixSup} F CFA',
                      style: AppTextStyles.body(color: AppColors.mediumGrey),
                    ),
                    value: optionValeur.id,
                    groupValue: selectedOptions[option.id],
                    onChanged: (value) {
                      setState(() {
                        selectedOptions[option.id] = value;
                        updateSelectedOption(option.id, value);
                      });
                    },
                  );
                }).toList(),
              )
            : Column(
                children: option.optionValeurs.map<Widget>((optionValeur) {
                  return CheckboxListTile(
                    activeColor: AppColors.primaryRed,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      optionValeur.valeur,
                      style: AppTextStyles.body(size: 'text5'),
                    ),
                    subtitle: Text(
                      '${optionValeur.prixSup} F CFA',
                      style: AppTextStyles.body(color: AppColors.mediumGrey),
                    ),
                    value: selectedOptionsList[option.id]
                            ?.contains(optionValeur.id) ??
                        false,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selectedOptionsList[option.id] ??= [];
                          if (selectedOptionsList[option.id]!.length <
                              option.maxSelection) {
                            selectedOptionsList[option.id]!
                                .add(optionValeur.id);
                            updateSelectedOptionsList(
                                option.id, selectedOptionsList[option.id]!);
                          } else {
                            SnackBarUtils.showError(
                              context: context,
                              message:
                                  'Vous ne pouvez sélectionner que ${option.maxSelection} options.',
                            );
                          }
                        } else {
                          selectedOptionsList[option.id]
                              ?.remove(optionValeur.id);
                          updateSelectedOptionsList(
                              option.id, selectedOptionsList[option.id]!);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
        const SizedBox(height: 20),
      ],
    );
  });
}
