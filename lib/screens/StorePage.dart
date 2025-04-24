import 'package:flutter/material.dart';

class SellerProfileScreen extends StatefulWidget {
  final String sellerId;
  final String sellerName;
  
  const SellerProfileScreen({
    super.key, 
    required this.sellerId,
    required this.sellerName,
  });

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  bool isFollowing = false;
  
  // Example seller info
  final Map<String, dynamic> sellerInfo = {
    'rating': 4.8,
    'reviewCount': 1254,
    'followerCount': 3765,
    'productCount': 127,
    'location': 'Antalya',
    'joinDate': '2021',
  };
  
  // Example product data
  final List<Map<String, dynamic>> products = [
    {
      'id': 1,
      'name': 'Organik Domates',
      'image': 'https://via.placeholder.com/150x150?text=Domates',
      'price': 14.99,
      'rating': 4.0,
      'reviewCount': 483,
    },
    {
      'id': 2,
      'name': 'Premium Patates',
      'image': 'https://via.placeholder.com/150x150?text=Patates',
      'price': 12.99,
      'rating': 4.3,
      'reviewCount': 142,
    },
    {
      'id': 3,
      'name': 'Çilek Fidesi (10 Adet)',
      'image': 'https://via.placeholder.com/150x150?text=Cilek',
      'price': 99.90,
      'rating': 4.9,
      'reviewCount': 253,
    },
    {
      'id': 4,
      'name': 'Organik Salatalık',
      'image': 'https://via.placeholder.com/150x150?text=Salatalik',
      'price': 39.90,
      'rating': 4.3,
      'reviewCount': 67,
    },
    {
      'id': 5,
      'name': 'Yerli Muz',
      'image': 'https://via.placeholder.com/150x150?text=Muz',
      'price': 49.90,
      'rating': 4.6,
      'reviewCount': 112,
    },
    {
      'id': 6,
      'name': 'Organik Gübre',
      'image': 'https://via.placeholder.com/150x150?text=Gubre',
      'price': 149.90,
      'rating': 4.8,
      'reviewCount': 321,
    },
  ];
  
  // Set to track favorite products
  final Set<int> favoriteProductIds = {};
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.sellerName,
          style: const TextStyle(color: Colors.black87, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Seller Header
          _buildSellerHeader(),
          
          // Products Section
          Expanded(
            child: _buildProductsGrid(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSellerHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Seller Avatar
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.orange.shade50,
                child: Text(
                  widget.sellerName[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Seller Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & verification badge
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.sellerName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified,
                          color: Colors.blue,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Rating & reviews
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '${sellerInfo['rating']} (${sellerInfo['reviewCount']} değerlendirme)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Location & Establishment
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          sellerInfo['location'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          'Üyelik: ${sellerInfo['joinDate']}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Follow button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  isFollowing = !isFollowing;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing ? Colors.grey.shade200 : Colors.orange,
                foregroundColor: isFollowing ? Colors.black87 : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                isFollowing ? 'Takip Ediliyor' : 'Takip Et',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Stats bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.shade200),
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Ürün', sellerInfo['productCount'].toString()),
                _buildDivider(),
                _buildStatItem('Takipçi', sellerInfo['followerCount'].toString()),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
  
  Widget _buildDivider() {
    return Container(
      height: 24,
      width: 1,
      color: Colors.grey.shade300,
    );
  }
  
  Widget _buildProductsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product);
      },
    );
  }
  
  Widget _buildProductCard(Map<String, dynamic> product) {
    final bool isFavorite = favoriteProductIds.contains(product['id']);
    final double rating = product['rating'] as double;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image and Favorite Button
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12)
                    ),
                    image: DecorationImage(
                      image: NetworkImage(product['image']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isFavorite) {
                          favoriteProductIds.remove(product['id']);
                        } else {
                          favoriteProductIds.add(product['id']);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.black54,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Product Details
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  product['name'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                
                // Rating
                Row(
                  children: [
                    // Generate stars based on rating
                    ...List.generate(5, (i) {
                      if (i < rating.floor()) {
                        // Full star
                        return const Icon(Icons.star, color: Colors.amber, size: 16);
                      } else if (i < rating.ceil() && rating % 1 != 0) {
                        // Half star
                        return const Icon(Icons.star_half, color: Colors.amber, size: 16);
                      } else {
                        // Empty star
                        return const Icon(Icons.star_border, color: Colors.amber, size: 16);
                      }
                    }),
                    const SizedBox(width: 4),
                    Text(
                      '(${product['reviewCount']})',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Price and Add to Cart
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${product['price']} TL',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Ürün sepete eklendi")),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          size: 20,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}