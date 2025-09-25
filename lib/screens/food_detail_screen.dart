import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../api/api_client.dart';
import '../models/boisson_plat_model.dart';
import '../models/dish_model.dart';
import '../repositories/user_repository.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../utils/snackbar_utils.dart';
import '../widgets/build_accompagnement_section.dart';
import '../widgets/boisson_option_radio.dart';
import '../widgets/gradient_text.dart';
import '../widgets/build_option_selector.dart';
import '../widgets/primary_button.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item_model.dart';
import '../services/api_service.dart';

class FoodDetailScreen extends StatefulWidget {
  final DishModel food;
  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late CartProvider cartProvider;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  late DishModel food;
  bool isLoading = true;
  List<BoissonPlatModel> boissonsPlat = [];
  Map<String, String?> selectedOptions = {};
  Map<String, int> selectedBoissons = {};
  Map<String, List<String>> selectedOptionsList = {};
  Map<String, int> selectedAccompagnements = {};
  CartItemModel? currentCartItem;
  int initialQuantity = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      cartProvider = Provider.of<CartProvider>(context, listen: false);
      await getFoodDetail();
      await getRestoDrinks();
      setState(() {
        isLoading = false;
        initialQuantity = cartProvider.getQuantityForProduct(widget.food.id);
      });
    });
  }

  // Méthode modifiée pour gérer correctement la quantité
  CartItemModel createCartItem({String? id}) {
    int currentQuantity = cartProvider.getQuantityForProduct(food.id);

    // Filtrer les accompagnements avec une quantité > 0
    final selectedAccompagnementList = selectedAccompagnements.entries
        .where((entry) => entry.value > 0)
        .map((entry) {
      final accompagnement = food.accompagnements.firstWhere(
        (a) => a.id == entry.key,
      );
      return {
        'id': accompagnement.id,
        'libelle': accompagnement.libelle,
        'quantity': entry.value,
        'price': accompagnement.price,
        'totalPrice': entry.value * accompagnement.price,
      };
    }).toList();

    // Extraire les options sélectionnées
    final selectedOptionsList = selectedOptions.entries
        .where((entry) => entry.value != null && entry.value!.isNotEmpty)
        .map((entry) {
      return {
        'optionId': entry.key,
        'optionValue': entry.value,
      };
    }).toList();

    // Filtrer les boissons avec une quantité > 0
    final selectedBoissonList =
        selectedBoissons.entries.where((entry) => entry.value > 0).map((entry) {
      final boisson = boissonsPlat.firstWhere((b) => b.id == entry.key);
      return {
        'id': boisson.id,
        'libelle': boisson.libelle,
        'quantity': entry.value,
        'price': boisson.price,
        'totalPrice': entry.value * boisson.price,
      };
    }).toList();

    return CartItemModel(
      id: id ?? DateTime.now().toString(),
      productId: food.id,
      quantity: currentQuantity > 0 ? currentQuantity : 1,
      itemType: 'FOOD',
      status: 1,
      deleted: false,
      dateCreation: DateTime.now(),
      dateEdition: DateTime.now(),
      productPrice: food.price,
      totalAmount: food.price * (currentQuantity > 0 ? currentQuantity : 1),
      dish: food,
      accompId:
          selectedAccompagnementList.map((e) => e['id'] as String).toList(),
      optionValue:
          selectedOptionsList.map((e) => e['optionValue'] as String).toList(),
      drinkId: selectedBoissonList.map((e) => e['id'] as String).toList(),
    );
  }

  Widget buildShimmerLoader() {
    return Column(
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 20,
            width: double.infinity,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 10),
        Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 50,
            width: double.infinity,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: buildShimmerLoader(),
        ),
      );
    }
    final imagePath = getFilePathResto(food.imageUrl);
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(TablerIcons.upload),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(TablerIcons.heart),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 60),
              child: Column(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: NetworkImage(imagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.libelle,
                        style: AppTextStyles.body(
                            size: "text2", fontWeight: "bold"),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              GradientText(
                                '${food.price} F CFA',
                                style: AppTextStyles.body(
                                    size: "text4", fontWeight: "bold"),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: AppColors.linearGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      TablerIcons.star_filled,
                                      color: AppColors.white,
                                      size: 10,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      //  widget.food.rating?.toString() ??
                                      '4.8',
                                      style: AppTextStyles.body(
                                          color: AppColors.white,
                                          size: "text7"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 42,
                            width: 120,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.lightGrey.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Consumer<CartProvider>(
                              builder: (context, cart, child) {
                                final cartItem = cart.items.values.firstWhere(
                                  (item) => item.productId == food.id,
                                  orElse: () => CartItemModel(
                                    id: DateTime.now().toString(),
                                    productId: food.id,
                                    quantity: 1,
                                    itemType: 'FOOD',
                                    status: 1,
                                    deleted: false,
                                    dateCreation: DateTime.now(),
                                    dateEdition: DateTime.now(),
                                    productPrice: food.price,
                                    totalAmount: food.price,
                                    dish: food,
                                  ),
                                );

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        // HapticFeedback.lightImpact();
                                        if (cartItem.quantity! > 0) {
                                          await _apiService
                                              .updateCart(cartItem.id!);
                                          cartProvider
                                              .decrementQuantity(cartItem.id!);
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
                                    const SizedBox(width: 5),
                                    Text('${cartItem.quantity}',
                                        style:
                                            AppTextStyles.body(size: "text7")),
                                    const SizedBox(width: 5),
                                    GestureDetector(
                                      onTap: () async {
                                        // HapticFeedback.lightImpact();
                                        cartProvider.addItem(cartItem);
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
                                );
                              },
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        food.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(color: AppColors.mediumGrey),
                      ),
                      const SizedBox(height: 20),
                      // Column(
                      //   children: food.option.map((option) {
                      //     return Column(
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: [
                      //         GradientText(
                      //           option.libelle,
                      //           style: AppTextStyles.body(
                      //               fontWeight: 'bold', size: 'text4'),
                      //         ),
                      //         Consumer<CartProvider>(
                      //             builder: (context, cart, child) {
                      //           final cartItem = cart.items.values.firstWhere(
                      //             (item) => item.productId == food.id,
                      //             orElse: () => CartItemModel(
                      //               id: DateTime.now().toString(),
                      //               productId: food.id,
                      //               quantity: 1,
                      //               itemType: 'FOOD',
                      //               status: 1,
                      //               deleted: false,
                      //               dateCreation: DateTime.now(),
                      //               dateEdition: DateTime.now(),
                      //               productPrice: food.price,
                      //               totalAmount: food.price,
                      //               dish: food,
                      //             ),
                      //           );
                      //           return PlatOptonRatio(
                      //             optionValeurs: option.optionValeurs,
                      //           );
                      //         }),
                      //         const SizedBox(height: 20),
                      //       ],
                      //     );
                      //   }).toList(),
                      // ),
                      if (boissonsPlat.isNotEmpty)
                        GradientText(
                          'Ajouter une boisson',
                          style: AppTextStyles.body(
                              fontWeight: 'bold', size: 'text4'),
                        ),
                      const SizedBox(height: 10),
                      BoissonOptionRadio(
                        optionValeurs: boissonsPlat,
                        selectedBoissons: selectedBoissons,
                        updateSelectedBoissons: updateSelectedBoissons,
                      ),
                      const SizedBox(height: 20),
                      const SizedBox(height: 20),
                      if (food.accompagnements.isNotEmpty)
                        buildAccompagnementSection(
                          food.accompagnements,
                          selectedAccompagnements: selectedAccompagnements,
                          updateSelectedAccompagnements:
                              updateSelectedAccompagnements,
                        ),
                      const SizedBox(height: 20), const SizedBox(height: 20),
                      Column(
                        children: food.option.map<Widget>((option) {
                          return buildOptionSelector(option,
                              updateSelectedOption: updateSelectedOption,
                              updateSelectedOptionsList:
                                  updateSelectedOptionsList,
                              selectedOptions: selectedOptions,
                              selectedOptionsList: selectedOptionsList);
                        }).toList(),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.5),
                  spreadRadius: 1,
                  blurRadius: 10,
                ),
              ],
            ),
            child: PrimaryButton(
              icon: TablerIcons.shopping_cart_plus,
              onPressed: () async {
                try {
                  for (var option in food.option) {
                    if (option.isRequired &&
                        (selectedOptions[option.id] == null ||
                            selectedOptionsList[option.id]?.isEmpty == true)) {
                      SnackBarUtils.showError(
                        context: context,
                        message:
                            'Veuillez sélectionner une option pour ${option.libelle}.',
                      );
                      return;
                    }
                  }
                  final cartItem = createCartItem();

                  // Vérifier si le panier contient des plats d'un autre restaurant
                  final existingItems = cartProvider.items.values;
                  if (existingItems.isNotEmpty) {
                    final existingRestaurantId =
                        existingItems.first.dish?.restaurant.id;
                    final newRestaurantId = food.restaurant.id;

                    if (existingRestaurantId != newRestaurantId) {
                      // Afficher une boîte de dialogue de confirmation
                      final shouldClear = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Center(
                            child: GradientText(
                              'Nouveau restaurant',
                              style: AppTextStyles.body(fontWeight: 'bold'),
                            ),
                          ),
                          content: Text(
                            'Votre panier contient des plats d\'un autre restaurant. Voulez-vous vider votre panier et ajouter ce nouveau plat ?',
                            style: AppTextStyles.body(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(
                                'Annuler',
                                style: AppTextStyles.body(
                                    color: AppColors.mediumGrey),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(
                                'Confirmer',
                                style: AppTextStyles.body(
                                    color: AppColors.primaryRed),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (shouldClear != true) return;

                      // Vider le panier existant
                      cartProvider.clearCart();
                      try {
                        await _apiService.clearCart();
                      } catch (e) {
                        SnackBarUtils.showError(
                          context: context,
                          message: "Erreur lors de la mise à jour du panier",
                        );
                        print("Erreur lors de la mise à jour du panier: $e");
                      }
                    }
                  }

                  // Ajouter le nouveau plat
                  cartProvider.addItem(cartItem);
                  print(cartItem.drinkId);
                  await _apiService.addToCart(cartItem);
                  Navigator.pop(context);
                } catch (e) {
                  debugPrint('Erreur détaillée: $e');
                  SnackBarUtils.showError(
                    context: context,
                    message: "Erreur lors de l'ajout au panier",
                  );
                }
              },
              text: 'Ajouter au panier',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> getFoodDetail() async {
    food = await _apiService.getFoodDetail(widget.food.id);
  }

  Future<void> getRestoDrinks() async {
    boissonsPlat = await _apiService.getRestoDrinks(widget.food.restaurant.id);
  }

  void updateSelectedOption(String optionId, String? value) {
    setState(() {
      selectedOptions[optionId] = value;
    });
  }

  void updateSelectedOptionsList(String optionId, List<String> values) {
    setState(() {
      selectedOptionsList[optionId] = values;
    });
  }

  void updateSelectedAccompagnements(String optionId, int quantity) {
    setState(() {
      selectedAccompagnements[optionId] = quantity;
    });
  }

  void updateSelectedBoissons(String boissonId, int quantity) {
    setState(() {
      selectedBoissons[boissonId] = quantity;
    });
  }
}
