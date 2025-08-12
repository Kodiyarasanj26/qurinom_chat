import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final String content;
  final bool isMe;
  final String? status;
  final VoidCallback onRetry;
  final String messageType;
  final DateTime timestamp;
  final String? senderProfilePictureUrl;

  const MessageBubble({
    super.key,
    required this.content,
    required this.isMe,
    this.status,
    required this.onRetry,
    this.messageType = 'text',
    required this.timestamp,
    this.senderProfilePictureUrl,
  });

  @override
  Widget build(BuildContext context) {
    Widget messageContent;
    if (messageType == 'text') {
      messageContent = Text(content);
    } else if (messageType == 'image') {
      messageContent = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          content,
          fit: BoxFit.cover,
          loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            height: 200,
            width: 200,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, color: Colors.red),
          ),
        ),
      );
    } else {
      // Handles other file types
      messageContent = Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, color: Colors.blue),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                content.split('/').last, // Simple way to get the filename from URL
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
      );
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display profile picture for other user's messages
                if (!isMe && senderProfilePictureUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(senderProfilePictureUrl!),
                    ),
                  ),
                Flexible(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.7,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[100] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(0),
                        bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
                      ),
                    ),
                    child: messageContent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Display timestamp
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                if (isMe && status == 'sending')
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                if (isMe && status == 'sent')
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.done_all, color: Colors.grey, size: 15),
                  ),
                // Retry button for failed messages
                if (isMe && status == 'failed')
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.red),
                    onPressed: onRetry,
                  ),

              ],
            ),
          ],
        ),
      ),
    );
  }
}
