import 'package:flutter/material.dart';
import '../services/shop_api_service.dart';

class SpecialOfferPopup extends StatefulWidget {
  final String targetBuyerId;
  final ShopApiService apiService;

  const SpecialOfferPopup({
    Key? key,
    required this.targetBuyerId,
    required this.apiService,
  }) : super(key: key);

  @override
  State<SpecialOfferPopup> createState() => _SpecialOfferPopupState();
}

class _SpecialOfferPopupState extends State<SpecialOfferPopup> {
  final _productIdCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _isLoading = false;

  void _submitOffer() async {
    // 1. Validasi input kosong
    if (_productIdCtrl.text.isEmpty ||
        _priceCtrl.text.isEmpty ||
        _qtyCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi!')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Hit API Create Special Offer di Golang
      final offerId = await widget.apiService.createSpecialOffer(
        productId: _productIdCtrl.text,
        targetBuyerId: widget.targetBuyerId,
        specialPrice: double.parse(_priceCtrl.text),
        qty: int.parse(_qtyCtrl.text),
      );

      // 3. Kalau sukses, tutup popup dan kembalikan Offer ID ke halaman sebelumnya
      if (offerId != null && mounted) {
        Navigator.pop(context, offerId);
      }
    } catch (e) {
      // Tampilkan pesan error dari backend
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding dinamis agar popup tidak tertutup keyboard HP
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Buat Penawaran Khusus",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _productIdCtrl,
            decoration: const InputDecoration(
              labelText: "ID Produk (Cari di bawah harga produk)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qtyCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Kuantitas (kg/pcs)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Harga Spesial (Rp)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _isLoading ? null : _submitOffer,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "Kirim Penawaran",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
