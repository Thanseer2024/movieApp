import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/models/movie_details.dart';
import 'package:movie_app/providers/movie_provider.dart';
import 'booking_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final String imdbID;
  const MovieDetailsScreen({super.key, required this.imdbID});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  Future<MovieDetails?>? _detailsFuture;

  int selectedDateIndex = 3;
  String selectedTime = "09:40 AM";

  final List<String> days = ["Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu"];
  final List<String> times = ["09:40 AM", "12:30 PM", "03:15 PM", "07:00 PM"];

  @override
  void initState() {
    super.initState();
    _detailsFuture = Provider.of<MovieProvider>(
      context,
      listen: false,
    ).getMovieDetails(widget.imdbID);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF110E11),
      body: FutureBuilder<MovieDetails?>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.hasError) {
            return const Center(
              child: Text(
                "Failed to load details",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final movie = snapshot.data!;
          final genres = movie.genre.split(',').map((e) => e.trim()).toList();
          final actors = movie.actors.split(',').map((e) => e.trim()).toList();

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  /// HERO SECTION
                  SliverAppBar(
                    expandedHeight: 260,
                    pinned: true,
                    backgroundColor: Colors.transparent,
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    actions: [
                      _circleIcon(Icons.favorite_border),
                      _circleIcon(Icons.share),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(movie.poster, fit: BoxFit.cover),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withOpacity(0.4),
                                  Colors.transparent,
                                  const Color(0xFF110E11),
                                ],
                              ),
                            ),
                          ),

                          /// WATCH TRAILER
                          Positioned(
                            bottom: 20,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: Colors.white54),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.play_arrow, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text(
                                      "Watch Trailer",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "SpaceGrotesk",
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
                  ),

                  /// BODY CONTENT
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// GENRES
                          Row(
                            children: genres.take(3).map((g) {
                              return Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  g,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontFamily: "SpaceGrotesk",
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),

                          /// TITLE
                          Text(
                            movie.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: "SpaceGrotesk",
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// META
                          Row(
                            children: [
                              _meta(movie.rated),
                              const SizedBox(width: 10),
                              _meta(movie.language.split(',')[0]),
                              const SizedBox(width: 10),
                              _meta(movie.runtime),
                            ],
                          ),

                          const SizedBox(height: 20),

                          /// PLOT
                          Text(
                            movie.plot,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.5,
                              fontSize: 13,
                              fontFamily: "SpaceGrotesk",
                            ),
                          ),

                          const SizedBox(height: 30),

                          /// CAST SECTION (Dynamic – horizontal scroll)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// Vertical CAST text
                                const RotatedBox(
                                  quarterTurns: -1,
                                  child: Text(
                                    "Cast",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: "SpaceGrotesk",
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 20),

                                /// Horizontal scrolling actors
                                Expanded(
                                  child: SizedBox(
                                    height: 50,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: actors.length,
                                      separatorBuilder: (_, __) => Container(
                                        width: 1,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        color: Colors.white24,
                                      ),
                                      itemBuilder: (_, i) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              actors[i],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: "SpaceGrotesk",
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            const Text(
                                              "Actor",
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                                fontFamily: "SpaceGrotesk",
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 280),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              /// BOTTOM BOOKING
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// DATE PICKER
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(7, (i) {
                            bool isSelected = i == selectedDateIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedDateIndex = i);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "1${i + 2}",
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.black
                                            : Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "SpaceGrotesk",
                                      ),
                                    ),
                                    Text(
                                      days[i],
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.black87
                                            : Colors.white54,
                                        fontSize: 10,
                                        fontFamily: "SpaceGrotesk",
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 18),

                      /// TIME PICKER
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: times.map((t) {
                            bool isSelected = t == selectedTime;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedTime = t);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withOpacity(0.15)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Text(
                                  t,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: "SpaceGrotesk",
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 22),

                      /// BOOK NOW
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingScreen(
                                  movieTitle: movie.title,
                                  subtitle: "in the Multiverse of Madness",
                                  date:
                                      "1${selectedDateIndex + 2} ${days[selectedDateIndex]}",
                                  time: selectedTime,
                                  row: "2",
                                  seats: "9, 10",
                                  posterUrl: movie.poster,
                                ),
                              ),
                            );
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE50914),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "BOOK NOW",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: "SpaceGrotesk",
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white24,
      ),
      child: IconButton(
        onPressed: () {},
        icon: Icon(icon, color: Colors.black),
      ),
    );
  }

  Widget _meta(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontFamily: "SpaceGrotesk",
        ),
      ),
    );
  }
}
