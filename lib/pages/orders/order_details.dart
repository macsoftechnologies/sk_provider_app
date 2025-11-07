import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gobuddy/utils/SizeConfig.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/button.dart';
import '../../utils/config.dart';
import '../../utils/my_colors.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Map<String, dynamic> orderData;
  final TextEditingController _orderCodeController = TextEditingController();
  int _selectedPaymentIndex = -1;
  bool _isVerified = false; // 🔹 New flag for Verify button state

  // New variables for extra service charge
  List<Map<String, dynamic>> _extraCharges = [];
  double _extraServiceTotal = 0.0;//_buildOrderCard

  // Add these variables to your state class
  List<File> _beforeImages = [];
  List<File> _afterImages = [];
  //Isswith service reasons
  // ✅ JSON for cancellation reasons
  final List<Map<String, dynamic>> cancelReasons = [
    {"id": 1, "reason": "Price Issue"},
    {"id": 2, "reason": "Lack of required skills"},
    {"id": 3, "reason": "Risky work"},
    {"id": 4, "reason": "Customer behaviour is not good"},
  ];

  int? _selectedReason;
  final TextEditingController _reasonController = TextEditingController();
  String _cancellationReason = '';
  //end

  @override
  void initState() {
    super.initState();
    // Simulating fetched JSON data
    const String jsonData = '''
{
  "orderId": "#356234",
  "location": "Sheela Nagar, Gajuwaka, Visakhapatnam",
  "dateTime": "10/8/2024  12:00 AM",
  "price": 599.0,
  "travelingCharge": 60.0,
  "status": "In Progress",
  "customerName": "D. Viswak Varma",
  "phoneNumber": "9876543210",
  "altPhoneNumber": "9075643210",
  "imageUrl": "https://img.freepik.com/free-photo/man-installing-air-conditioner_53876-13823.jpg",
  "services": [
    {
      "serviceTitle": "AC Installation",
      "serviceType": "AC Service"
    },
    {
      "serviceTitle": "AC Repair",
      "serviceType": "AC Maintenance"
    },
    {
      "serviceTitle": "Duct Cleaning",
      "serviceType": "Cleaning Service"
    }
  ]
}
''';
    orderData = json.decode(jsonData);
  }

  // Helper method to safely convert dynamic values to double
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final totalAmount =
        _parseDouble(orderData["price"]) +
        _parseDouble(orderData["travelingCharge"]) +
        _extraServiceTotal;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Container(
          margin: EdgeInsets.all(size.width * 0.02),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ Color(0xFFE6D867), // yellowish shade
                MyColors.appThemeLight,
                ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () =>  {
              Navigator.pushNamed(
                // ignore: use_build_context_synchronously
                context,
                Config.myOrdersRouteName,
              ),
            },
          ),
        ),
        title: Text(
          'Order Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: size.width * 0.05,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(size.width * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderCard(size),
            SizedBox(height: size.height * 0.02),
            _buildCustomerDetails(size),
            SizedBox(height: size.height * 0.02),
            _buildOrderCodeSection(size),
            SizedBox(height: size.height * 0.02),
            _buildUploadImagesSection(size),
            SizedBox(height: size.height * 0.02),
            _buildIssueButton(size),
            SizedBox(height: size.height * 0.02),
            _buildPriceDetails(size, totalAmount),
            SizedBox(height: size.height * 0.03),
            GradientButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pushReplacementNamed(Config.jobCalendarRouteName);
              },
              child: Text(
                'Submit Details',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.04,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Order Card
  Widget _buildOrderCard(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// LEFT COLUMN (Image + Status)
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  orderData["imageUrl"] ?? "https://via.placeholder.com/150",
                  width: size.width * 0.2,
                  height: size.width * 0.2,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: size.width * 0.2,
                      height: size.width * 0.2,
                      color: Colors.grey.shade200,
                      child: Icon(Icons.error, color: Colors.grey),
                    );
                  },
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: MyColors.lightBlueClr,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  orderData["status"] ?? "Unknown",
                  style: const TextStyle(
                    color: MyColors.darkBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: size.width * 0.04),

          /// RIGHT COLUMN (Details + Price + Icon)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// SERVICES LIST - Show all service titles and types
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildServicesList(size),
                ),
                SizedBox(height: size.height * 0.005),

                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: size.width * 0.04,
                      color: Colors.black54,
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        orderData["location"] ?? "Location not available",
                        style: TextStyle(fontSize: size.width * 0.035),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.005),

                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: size.width * 0.04,
                      color: Colors.black54,
                    ),
                    SizedBox(width: 4),
                    Text(
                      orderData["dateTime"] ?? "Date not available",
                      style: TextStyle(fontSize: size.width * 0.035),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.005),

                Text(
                  "Order id: ${orderData["orderId"] ?? "N/A"}",
                  style: TextStyle(
                    fontSize: size.width * 0.035,
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: size.height * 0.01),

                /// PRICE & NAVIGATION ICON ROW
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "₹${orderData["price"]?.toString() ?? "0.0"}",
                      style: TextStyle(
                        fontSize: size.width * 0.045,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        // Navigate to order details screen
                        Navigator.pushNamed(
                          context,
                          Config.ChatScreenRouteName,
                          arguments: {
                            "phone": orderData["phoneNumber"] ?? "9967675670",
                            "name": orderData["customerName"] ?? "Customer",
                          },
                        );
                      },
                      child: const Icon(
                        Icons.navigation,
                        color: Colors.orange,
                        size: 28,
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

  /// Helper method to build services list with null safety
  List<Widget> _buildServicesList(Size size) {
    // Check if services exists and is a List
    final services = orderData["services"];

    if (services == null || services is! List) {
      // Fallback to single service if services array doesn't exist
      return [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              orderData["serviceTitle"] ?? "Service",
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              orderData["serviceType"] ?? "General Service",
              style: TextStyle(
                color: Colors.grey,
                fontSize: size.width * 0.035,
              ),
            ),
          ],
        )
      ];
    }

    // If services list is empty
    if (services.isEmpty) {
      return [
        Text(
          "No services",
          style: TextStyle(
            fontSize: size.width * 0.045,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ];
    }

    // Build services list
    return List<Widget>.generate(services.length, (index) {
      final service = services[index];
      return Padding(
        padding: EdgeInsets.only(bottom: index == services.length - 1 ? 0 : 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service["serviceTitle"]?.toString() ?? "Service",
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              service["serviceType"]?.toString() ?? "General Service",
              style: TextStyle(
                color: Colors.grey,
                fontSize: size.width * 0.035,
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Order Code Section with Verify Button Logic
  Widget _buildOrderCodeSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Enter Order Code",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: size.width * 0.045,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _orderCodeController,
                enabled: !_isVerified,
                decoration: InputDecoration(
                  hintText: "Enter code",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.black
                    ),

                  ),
                ),
              ),
            ),
            SizedBox(width: size.width * 0.03),
            _isVerified
                ? Row(
              children: [
                Icon(Icons.check, color: MyColors.appThemeLight),
                SizedBox(width: 6),
                Text(
                  "Verified",
                  style: TextStyle(
                    color: MyColors.appThemeLight,
                    fontWeight: FontWeight.bold,
                    fontSize: size.width * 0.045,
                  ),
                ),
              ],
            )
                : SizedBox(
              width: size.width * 0.35,
              height: 44,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isVerified = true;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFE6D867), // yellowish shade
                        MyColors.appThemeLight, // green shade
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Verify",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize:size.width * 0.045,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Customer Details
  Widget _buildCustomerDetails(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Customer Details",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: size.width * 0.045,
            ),
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            "Name: ${orderData["customerName"]}",
            style: TextStyle(fontSize: size.width * 0.04),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Phone Number: ${orderData["phoneNumber"]}",
                style: TextStyle(fontSize: size.width * 0.04),
              ),
              const Icon(Icons.call, color: Colors.green, size: 20.0),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Alternative Number: ${orderData["altPhoneNumber"]}",
                style: TextStyle(fontSize: size.width * 0.04),
              ),
              const Icon(Icons.call, color: Colors.green, size: 20.0),
            ],
          ),
          SizedBox(height: size.height * 0.01),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.message, color: Colors.grey),
            label: const Text("Send message"),
          ),
        ],
      ),
    );
  }


  /// Upload Images Section
  Widget _buildUploadImagesSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Upload Before and After Service Images",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: size.width * 0.045,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "Before",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: size.width * 0.035,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            _buildImageScrollSection(size, _beforeImages, true),
            SizedBox(height: size.height * 0.015),
            Text(
              "After",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: size.width * 0.035,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            _buildImageScrollSection(size, _afterImages, false),
          ],
        ),
      ],
    );
  }

  /// Horizontal Scrollable Image Section
  Widget _buildImageScrollSection(Size size, List<File> images, bool isBefore) {
    return Container(
      height: size.width * 0.35 + 20, // Container height + padding
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Existing images
            ...images.asMap().entries.map((entry) {
              final index = entry.key;
              final imageFile = entry.value;
              return Padding(
                padding: EdgeInsets.only(right: size.width * 0.03),
                child: Stack(
                  children: [
                    Container(
                      width: size.width * 0.35,
                      height: size.width * 0.35,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          imageFile,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: Icon(Icons.error, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                    ),
                    // Delete button
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isBefore) {
                              _beforeImages.removeAt(index);
                            } else {
                              _afterImages.removeAt(index);
                            }
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: MyColors.lightRed1,
                            shape: BoxShape.circle,
                          ),
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            color: Colors.red,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Add button
            // Add button
            Padding(
              padding: EdgeInsets.only(right: size.width * 0.03),
              child: GestureDetector(
                onTap: () => _pickImage(isBefore),
                child: Container(
                  width: size.width * 0.35,
                  height: size.width * 0.35,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade100,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_library,
                        size: size.width * 0.08,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Add Image",
                        style: TextStyle(
                          fontSize: size.width * 0.03,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Image Picker Function
  Future<void> _pickImage(bool isBefore) async {
    try {
      final ImagePicker _picker = ImagePicker();
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          if (isBefore) {
            _beforeImages.add(File(image.path));
          } else {
            _afterImages.add(File(image.path));
          }
        });
      }
    } catch (e) {
      print("Error picking image: $e");
      // Show error message to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to pick image"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Issue Button
  Widget _buildIssueButton(Size size) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          _showCancelDialog(context);
        },
        child: const Text("Issue with service",style: TextStyle(color: Colors.black,fontSize: 15),),
      ),
    );
  }

  /// Price Details
  Widget _buildPriceDetails(Size size, double totalAmount) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.circle, size: 10),
              SizedBox(width: 5),
              Text("Pay after service",style: TextStyle(color: Colors.black54,fontSize: 17),),
            ],
          ),
          const Divider(),
          _priceRow("AC Installation", _parseDouble(orderData["price"])),

          // Display extra service charges
          if (_extraCharges.isNotEmpty)
            Column(
              children: _extraCharges.map((charge) {
                return _priceRow(
                  charge['description'] ?? 'Extra Service',
                  _parseDouble(charge['amount']),
                );
              }).toList(),
            ),

          _priceRow("Extra Service charge", null, isAdd: true),
          _priceRow(
            "Traveling Charge",
            _parseDouble(orderData["travelingCharge"]),
          ),
          const Divider(),
          _priceRow("Total Amount", totalAmount, isBold: true),
          SizedBox(height: size.height * 0.02),
          Container(
            padding: EdgeInsets.all(size.width * 0.04),
            decoration: BoxDecoration(
              color: MyColors.lightGreen2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Payment via",
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 17),
                ),
                _paymentOption(0, "Payment via PhonePe"),
                _paymentOption(1, "By hand cash"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
    String title,
    double? amount, {
    bool isBold = false,
    bool isAdd = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          GestureDetector(
            onTap: isAdd
                ? () {
                    _showAddServiceChargeDialog();
                  }
                : null,
            child: Text(
              isAdd
                  ? "ADD"
                  : amount != null
                  ? "₹${amount.toStringAsFixed(2)}"
                  : "",
              style: TextStyle(
                color: isAdd ? Colors.green : Colors.black,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // /// Popup for Adding Extra Service Charge - EXACT UI VERSION
  // void _showAddServiceChargeDialog() {
  //   final TextEditingController amountController = TextEditingController();
  //   final TextEditingController descController = TextEditingController();
  //   final formKey = GlobalKey<FormState>();
  //
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         child: Padding(
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const Text(
  //                 "Add Extra Service Charge",
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.w600,
  //                   fontSize: 18,
  //                   color: Colors.black87,
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //
  //               /// Amount Input
  //               TextFormField(
  //                 controller: amountController,
  //                 keyboardType: TextInputType.number,
  //                 decoration: InputDecoration(
  //                   prefixIcon: const Icon(
  //                     Icons.currency_rupee,
  //                     size: 17,
  //                     color: Colors.black54,
  //                   ),
  //                   hintText: "Enter Amount",
  //                   hintStyle: const TextStyle(
  //                     fontSize: 17,
  //                     color: Colors.black54,
  //                   ),
  //                   contentPadding:
  //                   const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
  //                   enabledBorder: OutlineInputBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                     borderSide: const BorderSide(color: Colors.black45),
  //                   ),
  //                   focusedBorder: OutlineInputBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                     borderSide: const BorderSide(color: Color(0xFFDFDFDF)),
  //                   ),
  //                 ),
  //                 validator: (value) {
  //                   if (value == null || value.isEmpty) {
  //                     return 'Please enter an amount';
  //                   }
  //                   if (double.tryParse(value) == null) {
  //                     return 'Please enter a valid number';
  //                   }
  //                   return null;
  //                 },
  //               ),
  //               const SizedBox(height: 10),
  //
  //               /// Description Input
  //               TextFormField(
  //                 controller: descController,
  //                 maxLines: 2,
  //                 decoration: InputDecoration(
  //                   hintText: "Add Description",
  //                   hintStyle: const TextStyle(
  //                     fontSize: 17,
  //                     color: Colors.black54,
  //                   ),
  //                   contentPadding:
  //                   const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
  //                   enabledBorder: OutlineInputBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                     borderSide: const BorderSide(color: Colors.black45),
  //                   ),
  //                   focusedBorder: OutlineInputBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                     borderSide: const BorderSide(color: Color(0xFFDFDFDF)),
  //                   ),
  //                 ),
  //                 validator: (value) {
  //                   if (value == null || value.isEmpty) {
  //                     return 'Please enter a description';
  //                   }
  //                   return null;
  //                 },
  //               ),
  //               const SizedBox(height: 16),
  //
  //               /// Add Button
  //               Center(
  //                 child: SizedBox(
  //                   width: 130,
  //                   height: 38,
  //                   child: ElevatedButton(
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: MyColors.appThemeLight,
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(6),
  //                       ),
  //                     ),
  //                     onPressed: () {
  //                       if (formKey.currentState?.validate() ?? false) {
  //                         double amount = double.parse(amountController.text);
  //                         String description = descController.text;
  //
  //                         setState(() {
  //                           _extraCharges.add({
  //                             'amount': amount,
  //                             'description': description,
  //                           });
  //                           _extraServiceTotal += amount;
  //                         });
  //
  //                         Navigator.pop(context);
  //                       }else{
  //                         ScaffoldMessenger.of(context).showSnackBar(
  //                           const SnackBar(
  //                             content: Text("Add button didn't work"),
  //                             backgroundColor: Colors.red,
  //                           ),
  //                         );
  //                       }
  //                     },
  //                     child: const Text(
  //                       "Add",
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 13,
  //                         fontWeight: FontWeight.w500,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }


  /// Popup for Adding Extra Service Charge - EXACT UI VERSION
  void _showAddServiceChargeDialog() {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form( // ADD THIS FORM WIDGET
              key: formKey, // ATTACH THE KEY TO FORM
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Add Extra Service Charge",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  /// Amount Input
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.currency_rupee,
                        size: 17,
                        color: Colors.black54,
                      ),
                      hintText: "Enter Amount",
                      hintStyle: const TextStyle(
                        fontSize: 17,
                        color: Colors.black54,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.black45),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFFDFDFDF)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an amount';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  /// Description Input
                  TextFormField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: "Add Description",
                      hintStyle: const TextStyle(
                        fontSize: 17,
                        color: Colors.black54,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.black45),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFFDFDFDF)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  /// Add Button
                  Center(
                    child: SizedBox(
                      width: 130,
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyColors.appThemeLight,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () {
                          if (formKey.currentState!.validate()) { // REMOVED NULL CHECK, NOW IT WILL WORK
                            double amount = double.parse(amountController.text);
                            String description = descController.text;

                            setState(() {
                              _extraCharges.add({
                                'amount': amount,
                                'description': description,
                              });
                              _extraServiceTotal += amount;
                            });

                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please fill all fields correctly"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: const Text(
                          "Add",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Widget _paymentOption(int index, String title) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentIndex = index;
        });
      },
      child: Row(
        children: [
          Expanded(
            flex: 9, // 90%
            child: Text(
              title,
              style: TextStyle(fontSize: 16),
              softWrap: true,
              maxLines: null,
            ),
          ),
          Expanded(
            flex: 1, // 10%
            child: Radio<int>(
              value: index,
              groupValue: _selectedPaymentIndex,
              activeColor: Colors.green, // Icon turns green when selected
              onChanged: (val) {
                setState(() {
                  _selectedPaymentIndex = val!;
                });
              },
            ),
          ),
        ],
      ),
    );
  }


  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding:
            EdgeInsets.symmetric(horizontal: width * 0.06, vertical: height * 0.03),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Issue with service ?',
                  style: TextStyle(
                      fontSize: width * 0.05,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87),
                ),
                SizedBox(height: height * 0.015),
                Text(
                  'Are you sure you want to Cancel the service',
                  textAlign: TextAlign.center,
                  style:
                  TextStyle(fontSize: width * 0.04, color: Colors.black54, height: 1.4),
                ),
                SizedBox(height: height * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: width * 0.3,
                      height: height * 0.055,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side:
                          BorderSide(color: Colors.grey.shade300, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('No',
                            style: TextStyle(
                                color: Colors.black87,
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(
                      width: width * 0.3,
                      height: height * 0.055,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _showCancelReasonSheet(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('Yes',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// ✅ Bottom sheet for cancel reasons
  void _showCancelReasonSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape:
      const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: width * 0.06,
                  right: width * 0.06,
                  top: height * 0.025),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Select the reason?",
                      style: TextStyle(
                          fontSize: width * 0.05,
                          fontWeight: FontWeight.w700,
                          color: Colors.black)),
                  SizedBox(height: height * 0.005),

                  Divider(height: height * 0.04, color: Colors.grey.shade300),
                  ...cancelReasons.map((reason) {
                    return Column(
                      children: [
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(reason['reason'],
                              style: TextStyle(
                                  fontSize: width * 0.043, color: Colors.black87)),
                          trailing: Radio<int>(
                            value: reason['id'],
                            groupValue: _selectedReason,
                            activeColor: Colors.orange,
                            onChanged: (val) {
                              setSheetState(() {
                                _selectedReason = val;
                              });
                            },
                          ),
                        ),
                        Divider(height: height * 0.02, color: Colors.grey.shade200),
                      ],
                    );
                  }),
                  SizedBox(height: height * 0.02),
                  SizedBox(
                    width: double.infinity,
                    child:ElevatedButton(
                      onPressed: _selectedReason != null
                          ? () {
                        Navigator.pop(context);

                        _showCancelRequestPopup(context);
                      }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedReason != null
                            ? Colors.orange
                            : Colors.grey.shade300,
                        padding: EdgeInsets.symmetric(vertical: height * 0.02),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Cancel Plan",
                        style: TextStyle(
                            color: _selectedReason != null
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontSize: width * 0.045,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCancelRequestPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // user must tap OK
      builder: (BuildContext context) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: width * 0.06, vertical: height * 0.03),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: width * 0.22,
                  width: width * 0.22,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFA726), // light orange background
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: width * 0.12,
                    ),
                  ),
                ),
                SizedBox(height: height * 0.025),
                Text(
                  "Cancel Request Submitted",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.05,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: height * 0.015),
                Text(
                  "Your cancellation request has been submitted. Sorry to see you go, one of our representatives will contact you to initiate cancellation or you can message/call us at 9347785705.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.04,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: height * 0.035),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // close popup
                      // Navigator.pushReplacementNamed(context, '/nextScreen');
                      // Replace '/nextScreen' with your actual screen route
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A651), // green
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: EdgeInsets.symmetric(vertical: height * 0.018),
                    ),
                    child: Text(
                      "Ok",
                      style: TextStyle(
                        fontSize: width * 0.045,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }



  /// Submit Button
  Widget _buildSubmitButton(Size size) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          // Remove backgroundColor and use foregroundColor for text color
          foregroundColor: Colors.white,
          // Set transparent background to allow the gradient to show
          backgroundColor: Colors.transparent,
          // Remove shadow
          elevation: 0,
        ),
        onPressed: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Details Submitted")));
        },
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFd4c900), Color(0xFF00ad20)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            alignment: Alignment.center,
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: size.height * 0.035 * 2, // Match button padding
            ),
            child: const Text(
              "Submit Details",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16, // Optional: adjust font size if needed
              ),
            ),
          ),
        ),
      ),
    );
  }
}
