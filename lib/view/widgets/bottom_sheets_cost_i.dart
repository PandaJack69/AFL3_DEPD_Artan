part of 'widgets.dart';

// Pastikan di file induk (widgets.dart) sudah ada import:
// import 'package:depd_mvvm_2025/model/international_cost.dart';

class BottomSheetsCostI extends StatelessWidget {
  // 1. Ubah tipe data menjadi InternationalCost
  final InternationalCost cost; 
  final VoidCallback onSelect;

  const BottomSheetsCostI({
    super.key, 
    required this.cost, 
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Indikator Drag
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // Gunakan Name (contoh: POS INDONESIA) atau Code jika null
                      cost.name ?? cost.code?.toUpperCase() ?? 'KURIR',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      cost.service ?? 'Layanan Regular',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              // Menampilkan Logo atau Icon berdasarkan Code (Opsional)
              const Icon(Icons.public, color: Colors.blue, size: 30),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 10),

          // 3. Isi Detail
          _buildDetailRow("Deskripsi", cost.description ?? "-"),
          const SizedBox(height: 12),
          
          // Format ETD (Estimated Time Delivery)
          _buildDetailRow(
            "Estimasi Tiba", 
            cost.etd != null && cost.etd!.isNotEmpty 
                ? "${cost.etd} Hari" 
                : " - ",
          ),
          const SizedBox(height: 12),

          // Format Mata Uang dan Harga
          _buildDetailRow(
            "Total Biaya", 
            // Menggabungkan Currency (USD/IDR) dengan Cost
            "${cost.currency ?? 'Rp'} ${_formatCurrency(cost.cost as double?)}", 
            isBoldValue: true, 
            valueColor: Colors.blue[800],
          ),
          
          const SizedBox(height: 30),

          // 4. Tombol Pilih
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSelect,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                "Pilih Layanan Ini",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi helper sederhana untuk memformat angka (agar tidak ada .0 di belakang jika bulat)
  String _formatCurrency(double? value) {
    if (value == null) return "0";
    // Jika angka bulat (contoh 150000.0), hilangkan .0
    if (value % 1 == 0) {
      return value.toInt().toString(); 
    }
    return value.toString();
  }

  Widget _buildDetailRow(String label, String value, {bool isBoldValue = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        // Flexible agar teks panjang tidak overflow
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
              fontSize: isBoldValue ? 16 : 14,
              color: valueColor ?? Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}