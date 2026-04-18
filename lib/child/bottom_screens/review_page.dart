import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:safemate/components/PrimaryButton.dart';
import 'package:safemate/components/custom_textfield.dart';
import 'package:safemate/utils/constants.dart';

class ReviewPage extends StatefulWidget {
  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  TextEditingController locationC = TextEditingController();
  TextEditingController viewsC = TextEditingController();
  bool isSaving = false;
  double ratings = 1.0;

  // Professional Dialog for adding reviews
  showAlert(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            title: const Text(
              "Share Your Experience",
              style: TextStyle(fontWeight: FontWeight.bold, color: kColorDarkRed),
            ),
            content: Form(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Help others by reviewing this location safety.",
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 20),
                      CustomTextField(
                        hintText: 'Location Name',
                        controller: locationC,
                        prefix: const Icon(Icons.location_on_outlined, color: kColorDarkRed),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: viewsC,
                        hintText: 'Write your review...',
                        maxLines: 3,
                        prefix: const Icon(Icons.rate_review_outlined, color: kColorDarkRed),
                      ),
                      const SizedBox(height: 20),
                      const Text("Safety Rating",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      RatingBar.builder(
                        initialRating: 1,
                        minRating: 1,
                        glow: false,
                        itemCount: 5,
                        itemSize: 32,
                        unratedColor: Colors.grey.shade300,
                        itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                        itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: kColorDarkRed),
                        onRatingUpdate: (rating) => ratings = rating,
                      ),
                    ],
                  ),
                )),
            actions: [
              TextButton(
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                  onPressed: () => Navigator.pop(context)),
              SizedBox(
                width: 100,
                child: PrimaryButton(
                    title: "POST",
                    onPressed: () {
                      saveReview();
                      Navigator.pop(context);
                    }),
              ),
            ],
          );
        });
  }

  saveReview() async {
    setState(() => isSaving = true);
    await FirebaseFirestore.instance.collection('reviews').add({
      'location': locationC.text,
      'views': viewsC.text,
      "ratings": ratings
    }).then((value) {
      setState(() {
        isSaving = false;
        locationC.clear();
        viewsC.clear();
        Fluttertoast.showToast(msg: 'Review posted successfully!');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Professional soft background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5, // Subtle shadow for depth
        centerTitle: true,
        title: const Text(
          "Public Reviews",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: isSaving
          ? const Center(child: CircularProgressIndicator(color: kColorDarkRed))
          : StreamBuilder(
        stream: FirebaseFirestore.instance.collection('reviews').snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kColorDarkRed));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text("No reviews yet", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final data = snapshot.data!.docs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: kColorDarkRed.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.location_on, color: kColorDarkRed, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    data['location'].toString().toUpperCase(),
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RatingBarIndicator(
                            rating: (data['ratings'] as num).toDouble(),
                            itemBuilder: (context, index) => const Icon(Icons.star_rounded, color: Colors.amber),
                            itemCount: 5,
                            itemSize: 20.0,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, thickness: 0.5),
                      ),
                      const Text(
                        "USER FEEDBACK",
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        data['views'],
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.black.withOpacity(0.8),
                            height: 1.5),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.pink, // Matching your app theme
        onPressed: () => showAlert(context),
        elevation: 3,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("WRITE REVIEW",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }
}