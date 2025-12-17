import 'package:flutter/material.dart';

class Category {
  final String name;
  final String imageUrl;
  final IconData? icon;

  const Category({required this.name, required this.imageUrl, this.icon});
}

const List<Category> mockCategories = [
  Category(name: 'Fashion', imageUrl: 'https://picsum.photos/500/500?image=123'),
  Category(name: 'Electronics', imageUrl: 'https://picsum.photos/500/500?image=124'),
  Category(name: 'Snacks', imageUrl: 'https://picsum.photos/500/500?image=125'),
  Category(name: 'Toys', imageUrl: 'https://picsum.photos/500/500?image=126'),
  Category(name: 'Beauty', imageUrl: 'https://picsum.photos/500/500?image=127'),
  Category(name: 'Home', imageUrl: 'https://picsum.photos/500/500?image=128'),
  Category(name: 'Scooter', imageUrl: 'https://picsum.photos/500/500?image=129'),
  Category(name: 'NewToys', imageUrl: 'https://picsum.photos/500/500?image=130'),
  Category(name: 'Flexing', imageUrl: 'https://picsum.photos/500/500?image=131'),
];
