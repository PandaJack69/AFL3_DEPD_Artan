part of 'widgets.dart';

class BottomSheetsCost extends StatelessWidget {
  // Ganti 'dynamic' dengan Tipe Model data Anda yang sebenarnya, misal: 'Costs'
  final dynamic cost; 
  final VoidCallback onSelect; // Callback ketika tombol 'Pilih' ditekan

  const BottomSheetsCost({
    super.key, 
    required this.cost, 
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding agar tidak tertutup keyboard/nav bar sistem
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Agar tinggi menyesuaikan konten
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Indikator Drag (Garis abu di atas)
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

          // 2. Header (Nama Layanan)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "${cost.code?.toUpperCase() ?? 'KURIER'} - ${cost.service ?? 'Layanan'}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.local_shipping_outlined, color: Colors.blue),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 10),

          // 3. Isi Detail
          _buildDetailRow("Deskripsi", cost.description ?? "-"),
          const SizedBox(height: 12),
          _buildDetailRow("Estimasi Tiba", "${cost.etd} Hari"),
          const SizedBox(height: 12),
          _buildDetailRow(
            "Total Biaya", 
            "Rp ${cost.cost}", // Bisa di-format currency formatter
            isBoldValue: true, 
            valueColor: Colors.blue[800],
          ),
          
          const SizedBox(height: 30),

          // 4. Tombol Pilih
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSelect, // Panggil callback dari parent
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

  // Widget kecil untuk baris detail (Private di dalam file ini saja)
  Widget _buildDetailRow(String label, String value, {bool isBoldValue = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
            fontSize: isBoldValue ? 16 : 14,
            color: valueColor ?? Colors.black,
          ),
        ),
      ],
    );
  }
}