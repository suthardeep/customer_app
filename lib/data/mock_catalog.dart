import 'package:aavak_egs/models/catalog_models.dart';
import 'package:aavak_egs/data/mock_products.dart';

// Simple static catalog: categories -> subcategories -> productIds
final List<CatalogCategory> mockCatalog = [
  CatalogCategory(
    id: 'c1',
    name: 'Health & Beauty',
    imageUrl: 'https://picsum.photos/500/500?image=201',
    subcategories: [
      CatalogSubcategory(
        id: 'hb_s1',
        name: 'Face Care',
        imageUrl: 'https://picsum.photos/200/200?image=202',
        productIds: ['p4', 'p6', 'p1', 'p2'],
      ),
      CatalogSubcategory(
        id: 'hb_s2',
        name: 'Skin Treatment',
        imageUrl: 'https://picsum.photos/200/200?image=203',
        productIds: ['p6', 'p4', 'p5', 'p2'],
      ),
      CatalogSubcategory(
        id: 'hb_s3',
        name: 'Makeup & Tools',
        imageUrl: 'https://picsum.photos/200/200?image=204',
        productIds: ['p1', 'p5', 'p2', 'p6'],
      ),
      CatalogSubcategory(
        id: 'hb_s4',
        name: 'Hair Care',
        imageUrl: 'https://picsum.photos/200/200?image=206',
        productIds: ['p2', 'p1', 'p5', 'p3'],
      ),
      CatalogSubcategory(
        id: 'hb_s5',
        name: 'Wellness',
        imageUrl: 'https://picsum.photos/200/200?image=206',
        productIds: ['p8', 'p6', 'p4', 'p5'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c2',
    name: 'Electronics',
    imageUrl: 'https://picsum.photos/500/500?image=203',
    subcategories: [
      CatalogSubcategory(
        id: 'el_s1',
        name: 'Audio',
        imageUrl: 'https://picsum.photos/200/200?image=204',
        productIds: ['p3', 'p7', 'p1', 'p2'],
      ),
      CatalogSubcategory(
        id: 'el_s2',
        name: 'Mobile Accessories',
        imageUrl: 'https://picsum.photos/200/200?image=214',
        productIds: ['p7', 'p3', 'p2', 'p5'],
      ),
      CatalogSubcategory(
        id: 'el_s3',
        name: 'Wearables',
        imageUrl: 'https://picsum.photos/200/200?image=215',
        productIds: ['p3', 'p7', 'p8', 'p1'],
      ),
      CatalogSubcategory(
        id: 'el_s4',
        name: 'Smart Home',
        imageUrl: 'https://picsum.photos/200/200?image=216',
        productIds: ['p7', 'p3', 'p8', 'p2'],
      ),
      CatalogSubcategory(
        id: 'el_s5',
        name: 'Gaming',
        imageUrl: 'https://picsum.photos/200/200?image=217',
        productIds: ['p1', 'p2', 'p3', 'p7'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c3',
    name: 'Fashion',
    imageUrl: 'https://picsum.photos/500/500?image=210',
    subcategories: [
      CatalogSubcategory(
        id: 'fa_s1',
        name: 'Men Clothing',
        imageUrl: 'https://picsum.photos/200/200?image=211',
        productIds: ['p1', 'p2', 'p5', 'p6'],
      ),
      CatalogSubcategory(
        id: 'fa_s2',
        name: 'Women Clothing',
        imageUrl: 'https://picsum.photos/200/200?image=218',
        productIds: ['p1', 'p5', 'p2', 'p6'],
      ),
      CatalogSubcategory(
        id: 'fa_s3',
        name: 'Footwear',
        imageUrl: 'https://picsum.photos/200/200?image=219',
        productIds: ['p2', 'p1', 'p7', 'p8'],
      ),
      CatalogSubcategory(
        id: 'fa_s4',
        name: 'Accessories',
        imageUrl: 'https://picsum.photos/200/200?image=220',
        productIds: ['p5', 'p1', 'p2', 'p3'],
      ),
      CatalogSubcategory(
        id: 'fa_s5',
        name: 'Kids Clothing',
        imageUrl: 'https://picsum.photos/200/200?image=221',
        productIds: ['p5', 'p1', 'p6', 'p2'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c4',
    name: 'Home & Fitness',
    imageUrl: 'https://picsum.photos/500/500?image=212',
    subcategories: [
      CatalogSubcategory(
        id: 'hf_s1',
        name: 'Fitness',
        imageUrl: 'https://picsum.photos/200/200?image=213',
        productIds: ['p8', 'p2', 'p1', 'p3'],
      ),
      CatalogSubcategory(
        id: 'hf_s2',
        name: 'Home Decor',
        imageUrl: 'https://picsum.photos/200/200?image=222',
        productIds: ['p5', 'p1', 'p8', 'p6'],
      ),
      CatalogSubcategory(
        id: 'hf_s3',
        name: 'Kitchen',
        imageUrl: 'https://picsum.photos/200/200?image=223',
        productIds: ['p5', 'p2', 'p1', 'p3'],
      ),
      CatalogSubcategory(
        id: 'hf_s4',
        name: 'Outdoor',
        imageUrl: 'https://picsum.photos/200/200?image=223',
        productIds: ['p7', 'p8', 'p1', 'p5'],
      ),
      CatalogSubcategory(
        id: 'hf_s5',
        name: 'Cleaning',
        imageUrl: 'https://picsum.photos/200/200?image=225',
        productIds: ['p5', 'p6', 'p4', 'p8'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c5',
    name: 'Snacks',
    imageUrl: 'https://picsum.photos/500/500?image=230',
    subcategories: [
      CatalogSubcategory(
        id: 'sn_s1',
        name: 'Chips & Crisps',
        imageUrl: 'https://picsum.photos/200/200?image=231',
        productIds: ['p9', 'p11', 'p12', 'p10'],
      ),
      CatalogSubcategory(
        id: 'sn_s2',
        name: 'Healthy Snacks',
        imageUrl: 'https://picsum.photos/200/200?image=232',
        productIds: ['p10', 'p12', 'p9', 'p11'],
      ),
      CatalogSubcategory(
        id: 'sn_s3',
        name: 'Chocolate & Candy',
        imageUrl: 'https://picsum.photos/200/200?image=233',
        productIds: ['p11', 'p9', 'p12', 'p10'],
      ),
      CatalogSubcategory(
        id: 'sn_s4',
        name: 'Protein & Bars',
        imageUrl: 'https://picsum.photos/200/200?image=234',
        productIds: ['p10', 'p12', 'p9', 'p11'],
      ),
      CatalogSubcategory(
        id: 'sn_s5',
        name: 'Gift Hampers',
        imageUrl: 'https://picsum.photos/200/200?image=235',
        productIds: ['p11', 'p12', 'p9', 'p10'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c6',
    name: 'Toys',
    imageUrl: 'https://picsum.photos/500/500?image=240',
    subcategories: [
      CatalogSubcategory(
        id: 'to_s1',
        name: 'Action & RC',
        imageUrl: 'https://picsum.photos/200/200?image=241',
        productIds: ['p14', 'p13', 'p16', 'p15'],
      ),
      CatalogSubcategory(
        id: 'to_s2',
        name: 'Educational',
        imageUrl: 'https://picsum.photos/200/200?image=242',
        productIds: ['p16', 'p13', 'p15', 'p14'],
      ),
      CatalogSubcategory(
        id: 'to_s3',
        name: 'Outdoor Play',
        imageUrl: 'https://picsum.photos/200/200?image=243',
        productIds: ['p14', 'p15', 'p13', 'p16'],
      ),
      CatalogSubcategory(
        id: 'to_s4',
        name: 'Soft Toys',
        imageUrl: 'https://picsum.photos/200/200?image=244',
        productIds: ['p15', 'p13', 'p16', 'p14'],
      ),
      CatalogSubcategory(
        id: 'to_s5',
        name: 'Building Sets',
        imageUrl: 'https://picsum.photos/200/200?image=244',
        productIds: ['p13', 'p16', 'p14', 'p15'],
      ),
    ],
  ),
  CatalogCategory(
    id: 'c7',
    name: 'Baby & Kids',
    imageUrl: 'https://picsum.photos/500/500?image=250',
    subcategories: [
      CatalogSubcategory(
        id: 'bk_s1',
        name: 'Diapers',
        imageUrl: 'https://picsum.photos/200/200?image=251',
        productIds: ['p17', 'p18', 'p19', 'p20'],
      ),
      CatalogSubcategory(
        id: 'bk_s2',
        name: 'Bath & Skincare',
        imageUrl: 'https://picsum.photos/200/200?image=252',
        productIds: ['p19', 'p18', 'p17', 'p12'],
      ),
      CatalogSubcategory(
        id: 'bk_s3',
        name: 'Feeding',
        imageUrl: 'https://picsum.photos/200/200?image=253',
        productIds: ['p12', 'p17', 'p18', 'p19'],
      ),
      CatalogSubcategory(
        id: 'bk_s4',
        name: 'Strollers & Gear',
        imageUrl: 'https://picsum.photos/200/200?image=254',
        productIds: ['p20', 'p17', 'p15', 'p16'],
      ),
      CatalogSubcategory(
        id: 'bk_s5',
        name: 'Toys for Kids',
        imageUrl: 'https://picsum.photos/200/200?image=255',
        productIds: ['p13', 'p15', 'p14', 'p16'],
      ),
    ],
  ),
];

// Mock reviews mapped by product id
final Map<String, List<ProductReview>> mockProductReviews = {
  for (var p in mockProducts)
    p.id: [
      ProductReview(
        id: '${p.id}_r1',
        productId: p.id,
        author: 'User_A',
        rating: 5,
        date: DateTime(2025, 10, 12),
        title: 'Exceeded my expectations!',
        body: 'Great product, performs as expected.',
        mediaUrls: [p.imageUrl],
      ),
      ProductReview(
        id: '${p.id}_r2',
        productId: p.id,
        author: 'User_B',
        rating: 4,
        date: DateTime(2025, 9, 30),
        title: 'Good value for money',
        body: 'Satisfied with the purchase.',
        mediaUrls: [],
      ),
      ProductReview(
        id: '${p.id}_r3',
        productId: p.id,
        author: 'Happy_Customer',
        rating: 3,
        date: DateTime(2025, 8, 15),
        title: 'Decent for the price',
        body: 'Does the job, but could be improved in build quality.',
        mediaUrls: [
          p.imageUrl,
          'https://picsum.photos/600/400?image=${30 + mockProducts.indexOf(p)}',
        ],
      ),
    ],
};
