import 'package:flutter/material.dart';

// --- MOCK DATA STRUCTURES ---

// Define a model for the video data to ensure type safety and clarity
class VideoTutorial {
  final String id;
  final String title;
  final String description;
  final String imageUrl; // Placeholder image URL or asset for the video thumbnail
  final String duration; // e.g., "10:40"
  final String progress; // e.g., "5:23"
  final double progressPercent; // 0.0 to 1.0 (for progress bar)
  final String videoUrl; // The actual video URL (e.g., YouTube or direct link)
  final Color? bgColor; // Background color for the video card (optional)

  VideoTutorial({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.duration,
    required this.progress,
    required this.progressPercent,
    required this.videoUrl,
    this.bgColor, // Optional parameter
  });
}

// Global mock data to power the screen
final List<VideoTutorial> mockTutorials = [
  VideoTutorial(
    id: '1',
    title: "Provider acceptance and registration Video",
    description: "Provider will convey any change in the actual price after assessment if you need to cancel the ordered job for some reason.",
    imageUrl: 'assets/images/video_thumb_1.jpg',
    duration: "10:40",
    progress: "5:23",
    progressPercent: 0.5,
    videoUrl: "https://www.youtube.com/watch?v=0nTjsPJP3VA",
    bgColor: Color(0xFF8B6914), // Brown/orange color
  ),
  VideoTutorial(
    id: '2',
    title: "Provider training-building Customer Trust",
    description: "Provider will convey any change in the actual price after assessment if you need to cancel the ordered job for some reason.",
    imageUrl: 'assets/images/video_thumb_2.jpg',
    duration: "8:15",
    progress: "0:00",
    progressPercent: 0.0,
    videoUrl: "https://www.youtube.com/watch?v=0nTjsPJP3VA",
    bgColor: Color(0xFF6B9B3C), // Green color
  ),
  VideoTutorial(
    id: '3',
    title: "How to use the earnings dashboard features effectively",
    description: "A quick guide to maximizing your profits using our analytical tools and reports.",
    imageUrl: 'assets/images/video_thumb_3.jpg',
    duration: "6:50",
    progress: "6:50",
    progressPercent: 1.0,
    videoUrl: "https://youtube.com/video3",
    bgColor: Color(0xFF3B7D8C), // Teal color
  ),
];

// --- MAIN SCREEN WIDGET ---

class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  // State management for watched videos
  // Stores the ID of videos that are fully watched (progressPercent >= 1.0)
  late List<String> _watchedVideoIds;

  @override
  void initState() {
    super.initState();
    // Initialize the watched videos based on the mock data's initial progress
    _watchedVideoIds = mockTutorials
        .where((v) => v.progressPercent >= 1.0)
        .map((v) => v.id)
        .toList();
  }

  // Helper method to simulate a video being fully watched
  void _markVideoAsWatched(String videoId) {
    if (!_watchedVideoIds.contains(videoId)) {
      setState(() {
        _watchedVideoIds.add(videoId);
        // In a real app, you would also update the backend/database here.
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use MediaQuery for device dimensions
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: _buildCustomAppBar(screenWidth),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: screenHeight * 0.02,
          bottom: screenHeight * 0.12, // Space for the bottom navigation bar
        ),
        child: Column(
          children: mockTutorials.map((video) {
            bool isWatched = _watchedVideoIds.contains(video.id);
            return TutorialVideoCard(
              video: video,
              isWatched: isWatched,
              onVideoWatched: _markVideoAsWatched,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            );
          }).toList(),
        ),
      ),
    );
  }

  // --- Reusable UI Components ---
  AppBar _buildCustomAppBar(double screenWidth) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: screenWidth * 0.04,
      title: Row(
        children: [
          Container(
            width: screenWidth * 0.11, // Responsive but similar to 45
            height: screenWidth * 0.11,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.green],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: screenWidth * 0.05, // Responsive icon size
              ),
              padding: const EdgeInsets.only(left: 5.0),
            ),
          ),
          SizedBox(width: screenWidth * 0.04),
          Text(
            'Tutorials',
            style: TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: screenWidth * 0.05,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// --- REUSABLE VIDEO CARD WIDGET ---

class TutorialVideoCard extends StatelessWidget {
  final VideoTutorial video;
  final bool isWatched;
  final Function(String) onVideoWatched;
  final double screenWidth;
  final double screenHeight;

  const TutorialVideoCard({
    super.key,
    required this.video,
    required this.isWatched,
    required this.onVideoWatched,
    required this.screenWidth,
    required this.screenHeight,
  });

  // Helper method to get background color based on video index
  Color _getBackgroundColor(int index) {
    final colors = [
      Color(0xFF8B6914), // Brown/orange
      Color(0xFF6B9B3C), // Green
      Color(0xFF3B7D8C), // Teal
      Color(0xFFD4761C), // Orange
      Color(0xFF5C7A99), // Blue
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.012,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Video Thumbnail/Player Placeholder
          _buildVideoPlaceholder(context),

          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Title and Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Show green checkmark only if video is fully watched
                    if (isWatched)
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0, top: 2.0),
                        child: Container(
                          width: screenWidth * 0.08,
                          height: screenWidth * 0.08,
                          decoration: BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: screenWidth * 0.045,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0, top: 2.0),
                        child: Container(
                          width: screenWidth * 0.08,
                          height: screenWidth * 0.08,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.grey.shade400,
                            size: screenWidth * 0.045,
                          ),
                        ),
                      ),

                    Expanded(
                      child: Text(
                        video.title,
                        style: TextStyle(
                          fontSize: screenWidth * 0.042,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.01),

                // 3. Description
                Padding(
                  padding: EdgeInsets.only(left: screenWidth * 0.105),
                  child: Text(
                    video.description,
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Color(0xFF757575),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Mimics the complex video player UI from the image
  Widget _buildVideoPlaceholder(BuildContext context) {
    // Aspect ratio of 16:9 for the video player
    final double videoHeight = screenWidth * 0.92 * (9 / 16);

    // Get background color - use video's bgColor if available, otherwise generate one
    final int videoIndex = mockTutorials.indexWhere((v) => v.id == video.id);
    final Color backgroundColor = video.bgColor ?? _getBackgroundColor(videoIndex >= 0 ? videoIndex : 0);

    return Container(
      width: screenWidth * 0.92,
      height: videoHeight,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background gradient matching the design
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    backgroundColor,
                    backgroundColor.withOpacity(0.8),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),

            // 2. Mock content design (phone mockup on right side)
            Positioned(
              right: screenWidth * 0.05,
              top: videoHeight * 0.15,
              bottom: videoHeight * 0.15,
              child: Container(
                width: screenWidth * 0.25,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Share button (top right)
            Positioned(
              top: screenWidth * 0.03,
              right: screenWidth * 0.03,
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.share,
                  color: Colors.white,
                  size: screenWidth * 0.05,
                ),
              ),
            ),

            // 4. Play/Pause button (center)
            Center(
              child: GestureDetector(
                onTap: () {
                  // Handle video play
                },
                child: Container(
                  width: screenWidth * 0.16,
                  height: screenWidth * 0.16,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    video.progressPercent > 0 && video.progressPercent < 1.0
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: screenWidth * 0.08,
                  ),
                ),
              ),
            ),

            // 5. Bottom controls
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.6),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Time and controls row
                    Row(
                      children: [
                        Text(
                          video.progress,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.032,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          ' / ',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: screenWidth * 0.032,
                          ),
                        ),
                        Text(
                          video.duration,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.032,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () {
                            // Handle fullscreen
                          },
                          child: Icon(
                            Icons.fullscreen,
                            color: Colors.white,
                            size: screenWidth * 0.06,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: video.progressPercent,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF9800),
                        ),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Optional: Debug button to mark as watched (remove in production)
            Positioned(
              top: 5,
              left: 5,
              child: IconButton(
                icon: Icon(
                  isWatched ? Icons.check_box : Icons.check_box_outline_blank,
                  color: Colors.white,
                ),
                onPressed: () {
                  onVideoWatched(video.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${video.title} marked as watched!'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Color(0xFF4CAF50),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}