import 'package:flutter/material.dart';
import '../services/shop_api_service.dart';
import '../utils/currency_format.dart';

class DirectCheckoutScreen extends StatefulWidget {
  final String offerId;
  final ShopApiService apiService;

  const DirectCheckoutScreen({
    Key? key,
    required this.offerId,
    required this.apiService,
  }) : super(key: key);

  @override
  State<DirectCheckoutScreen> createState() => _DirectCheckoutScreenState();
}

class _DirectCheckoutScreenState extends State<DirectCheckoutScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _offerData;

  @override
  void initState() {
    super.initState();
    _fetchOfferDetails();
  }

  // Tembak API untuk ambil detail offer dan produknya sekaligus
  Future<void> _fetchOfferDetails() async {
    try {
      final data = await widget.apiService.getSpecialOffer(widget.offerId);
      setState(() {
        _offerData = data;
        _isLoading = false;
      });
    } catch (e) {
      // Menangkap error dari backend (misal: "Bukan untuk user ini" / "Sudah Expired")
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. KONDISI LOADING
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 2. KONDISI ERROR (Validasi Backend Gagal)
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Penawaran Khusus')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 80),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!.replaceAll("Exception: ", ""),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali ke Chat'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. KONDISI SUKSES (Tampilkan Rincian Tagihan)
    final product = _offerData!['product'];
    final double specialPrice = (_offerData!['special_price'] ?? 0).toDouble();
    final int qty = _offerData!['qty'];
    final double totalBayar = specialPrice * qty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Checkout Penawaran Khusus'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Peringatan 1x24 Jam
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.timer, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Penawaran ini hanya berlaku 1x24 jam sejak dibuat.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Detail Produk
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Image.network(
                  product['image_url'],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => const Icon(Icons.image),
                ),
                title: Text(
                  product['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Harga Normal: ${CurrencyFormat.convertToIdr(product['price'])}/kg\nKuantitas: $qty kg',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rincian Harga Spesial
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Harga Spesial Disepakati'),
                      Text(
                        '${CurrencyFormat.convertToIdr(specialPrice)} / kg',
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              // --- INTEGRASI MIDTRANS / PAYMENT GATEWAY DI SINI NANTINYA ---
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Memproses Pembayaran (Simulasi)...'),
                ),
              );
            },
            child: Text(
              'Bayar Langsung ${CurrencyFormat.convertToIdr(totalBayar)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
