import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/theme/spendly_palette.dart';
import '../../core/date/reference_month.dart';

const paymentMethodLabels = {
  'CREDIT': 'Crédito',
  'DEBIT': 'Débito',
  'PIX': 'Pix',
  'CASH': 'Dinheiro',
  'OTHER': 'Outros',
};

const scopeLabels = {'PERSONAL': 'Pessoal', 'SHARED': 'Compartilhada'};

const _categoryIcons = <String, (IconData, String)>{
  'home': (Icons.home_outlined, 'Casa'),
  'shopping_cart': (Icons.shopping_cart_outlined, 'Carrinho de compras'),
  'directions_car': (Icons.directions_car_outlined, 'Carro'),
  'medical_services': (Icons.medical_services_outlined, 'Saúde'),
  'school': (Icons.school_outlined, 'Escola'),
  'sports_esports': (Icons.sports_esports_outlined, 'Videogame'),
  'restaurant': (Icons.restaurant, 'Restaurante'),
  'shopping_bag': (Icons.shopping_bag_outlined, 'Sacola de compras'),
  'subscriptions': (Icons.subscriptions_outlined, 'Assinaturas'),
  'flight': (Icons.flight, 'Avião'),
  'savings': (Icons.savings_outlined, 'Cofrinho'),
  'trending_up': (Icons.trending_up, 'Gráfico em alta'),
  'pets': (Icons.pets, 'Pets'),
  'fitness_center': (Icons.fitness_center, 'Academia'),
  'receipt_long': (Icons.receipt_long_outlined, 'Conta a pagar'),
  'card_giftcard': (Icons.card_giftcard, 'Presente'),
  'category': (Icons.category_outlined, 'Categoria'),
  'bolt': (Icons.bolt, 'Energia'),
  'water_drop': (Icons.water_drop_outlined, 'Água'),
  'wifi': (Icons.wifi, 'Internet'),
  'phone_iphone': (Icons.phone_iphone, 'Celular'),
  'local_gas_station': (Icons.local_gas_station_outlined, 'Combustível'),
  'directions_bus': (Icons.directions_bus_outlined, 'Ônibus'),
  'local_pharmacy': (Icons.local_pharmacy_outlined, 'Farmácia'),
  'child_care': (Icons.child_care, 'Filhos'),
  'checkroom': (Icons.checkroom, 'Roupas'),
  'local_cafe': (Icons.local_cafe_outlined, 'Café'),
  'local_bar': (Icons.local_bar_outlined, 'Bar'),
  'movie': (Icons.movie_outlined, 'Cinema'),
  'music_note': (Icons.music_note_outlined, 'Música'),
  'menu_book': (Icons.menu_book_outlined, 'Livros'),
  'build': (Icons.build_outlined, 'Manutenção'),
  'volunteer_activism': (Icons.volunteer_activism_outlined, 'Doações'),
  'account_balance': (Icons.account_balance_outlined, 'Banco'),
  'credit_card': (Icons.credit_card, 'Cartão de crédito'),
  'work': (Icons.work_outline, 'Trabalho'),
};

/// Ícones oferecidos no formulário de categoria, pelo nome do Material Symbols que a API guarda.
final categoryIconNames = List<String>.unmodifiable(_categoryIcons.keys);

/// Cores oferecidas no formulário de categoria, com o nome lido pelo leitor de tela.
/// São dados enviados à API (#RRGGBB), não tokens da marca: são as das categorias iniciais.
const categoryColorOptions = {
  '#5275D8': 'Azul',
  '#2E9E6B': 'Verde',
  '#3A8FB7': 'Azul-claro',
  '#D9534F': 'Vermelho',
  '#6C5CE7': 'Roxo',
  '#A995E8': 'Lilás',
  '#E67E22': 'Laranja',
  '#D46BA3': 'Rosa',
  '#8E6CC9': 'Violeta',
  '#1FA2A6': 'Turquesa',
  '#C9A227': 'Mostarda',
  '#4CAF50': 'Verde-claro',
  '#7A8199': 'Cinza',
};

IconData categoryIcon(String name) =>
    _categoryIcons[name]?.$1 ?? Icons.category_outlined;

String categoryIconLabel(String name) => _categoryIcons[name]?.$2 ?? name;

IconData scopeIcon(String scope) =>
    scope == 'SHARED' ? Icons.group_outlined : Icons.person_outline;

Date defaultExpenseDate(ReferenceMonth month, DateTime today) =>
    ReferenceMonth.fromDate(today) == month
    ? Date(today.year, today.month, today.day)
    : Date(month.year, month.month, 1);

final budgetGroupLabels = {
  CategoryBudgetGroupEnum.NEEDS: 'Necessidades',
  CategoryBudgetGroupEnum.WANTS: 'Desejos',
  CategoryBudgetGroupEnum.SAVINGS: 'Poupança e investimentos',
  CategoryBudgetGroupEnum.UNCLASSIFIED: 'Sem classificação',
};

const budgetGroupIcons = {
  'NEEDS': Icons.shield_outlined,
  'WANTS': Icons.favorite_border,
  'SAVINGS': Icons.savings_outlined,
  'UNCLASSIFIED': Icons.help_outline,
};

/// Cor da categoria para desenhar no tema atual. No escuro ela é clareada para manter o contraste
/// do ícone; o valor enviado à API não muda.
Color categoryColor(BuildContext context, String hex) {
  final palette = context.palette;
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  if (hex.length != 7 || value == null) {
    return palette.primary;
  }
  final color = Color(0xFF000000 | value);
  return Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(color, palette.textPrimary, 0.35)!
      : color;
}
