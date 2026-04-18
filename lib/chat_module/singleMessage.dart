import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';

class SingleMessage extends StatelessWidget {
  final String? message;
  final bool? isMe;
  final String? image;
  final String? type;
  final String? friendName;
  final String? myName;
  final Timestamp? date;

  const SingleMessage({
    super.key,
    this.message,
    this.isMe,
    this.image,
    this.type,
    this.friendName,
    this.myName,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Improved Date Formatting
    DateTime d = date != null ? date!.toDate() : DateTime.now();
    String cdate = "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";

    // Define professional colors
    final Color bubbleColor = isMe! ? Colors.pink : const Color(0xFF262626);
    final TextAlign messageAlign = isMe! ? TextAlign.right : TextAlign.left;
    final CrossAxisAlignment bubbleAlign = isMe! ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Container(
      width: size.width,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      alignment: isMe! ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: bubbleAlign,
        children: [
          // User Name Header (Subtle)
          Padding(
            padding: const EdgeInsets.only(bottom: 2, left: 4, right: 4),
            child: Text(
              isMe! ? "You" : friendName!,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),

          // Main Message Bubble
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size.width * 0.75),
            child: Container(
              decoration: BoxDecoration(
                color: bubbleColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe! ? const Radius.circular(16) : const Radius.circular(0),
                  bottomRight: isMe! ? const Radius.circular(0) : const Radius.circular(16),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe! ? const Radius.circular(16) : const Radius.circular(0),
                  bottomRight: isMe! ? const Radius.circular(0) : const Radius.circular(16),
                ),
                child: _buildMessageContent(context, cdate),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, String time) {
    // 1. LOCATION TYPE
    if (type == "link") {
      return GestureDetector(
        onTap: () async {
          try {
            await launchUrl(Uri.parse(message!));
          } catch (e) {
            Fluttertoast.showToast(msg: 'Cannot open location');
          }
        },
        child: Column(
          children: [
            Image.asset(
              'assets/map_location-pic.jpg',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Container(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Shared Location",
                    style: TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tap to view map", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(time, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      );
    }

    // 2. IMAGE TYPE
    if (type == "img") {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CachedNetworkImage(
            imageUrl: message!,
            fit: BoxFit.cover,
            placeholder: (context, url) => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2))
            ),
            errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.white),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 4, top: 2),
            child: Text(time, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ),
        ],
      );
    }

    // 3. TEXT OR OTHER TYPE
    bool isUrgentLink = type != "text"; // Handles the final fallback container logic

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          isUrgentLink
              ? GestureDetector(
            onTap: () async => await launchUrl(Uri.parse("$message")),
            child: Text(
              message!,
              style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic, decoration: TextDecoration.underline),
            ),
          )
              : Text(
            message!,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
        ],
      ),
    );
  }
}