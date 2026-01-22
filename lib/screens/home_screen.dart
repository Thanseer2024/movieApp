import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/providers/movie_provider.dart';
import 'package:movie_app/screens/movie_details_screen.dart';
import 'package:movie_app/models/movie.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController(viewportFraction: 0.6);
  int _selectedIndex = 0;
  int _currentHeroIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MovieProvider>(context, listen: false).fetchHomeScreenData();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _searchMovies() {
    if (_searchController.text.isNotEmpty) {
      Provider.of<MovieProvider>(
        context,
        listen: false,
      ).searchMovies(_searchController.text);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MovieProvider>(context);
    final bool isSearching = _searchController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2B161B), Color(0xFF000000)],
            stops: [0.0, 0.5],
          ),
        ),
        child: Stack(
          children: [
            isSearching
                ? _buildSearchResults(provider)
                : _buildHomeContent(provider),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 98,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(
                        0xFF2B0C0C,
                      ).withOpacity(0.9), // Dark Reddish Brown top
                      Colors.black,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem(Icons.home_filled, "Home", 0),
                        _buildNavItem(Icons.search, "Find", 1),
                        _buildNavItem(Icons.bookmark_border, "Saved", 2),
                        _buildProfileNavItem(
                          "Profile",
                          3,
                        ), // Special case for profile
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: isSelected
                ? BoxDecoration(
                    color: const Color(
                      0xFFD92027,
                    ), // Specific red from screenshot
                    borderRadius: BorderRadius.circular(
                      16,
                    ), // Rounded square/squircle
                  )
                : null,
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 28,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontFamily: "SpaceGrotesk",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileNavItem(String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50, // Match visual size approx
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
              image: const DecorationImage(
                // Placeholder avatar image
                image: NetworkImage("https://i.pravatar.cc/150?u=movieapp"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontFamily: "SpaceGrotesk",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(MovieProvider provider) {
    return Column(
      children: [
        const SizedBox(height: 100), // Space for search bar
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: provider.movies.length,
                  itemBuilder: (ctx, i) => _buildMovieCard(provider.movies[i]),
                ),
        ),
        const SizedBox(height: 100), // Space for bottom nav
      ],
    );
  }

  Widget _buildHomeContent(MovieProvider provider) {
    if (provider.isHomeLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Use trending movies for the Hero Carousel
    final heroMovies = provider.trendingMovies;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hero Section (Combined with Search)
          if (heroMovies.isNotEmpty) _buildHeroCarousel(heroMovies),

          const SizedBox(height: 10),

          // 2. Trending Section
          _buildSectionHeader("Trending Movie Near You"),
          _buildHorizontalList(provider.trendingMovies),

          const SizedBox(height: 20),

          // 3. Upcoming Section (Vertical cards as per design)
          _buildSectionHeader("Upcoming"),
          _buildUpcomingList(provider.upcomingMovies),

          const SizedBox(height: 120), // Bottom Safe Area
        ],
      ),
    );
  }

  Widget _buildHeroCarousel(List<Movie> movies) {
    // In design, the background is the current movie poster blurred/darkened
    // And the carousel sits on top.
    final currentMovie = movies.isNotEmpty
        ? movies[_currentHeroIndex % movies.length]
        : null;

    return SizedBox(
      height: 600, // Total Hero Height
      child: Stack(
        children: [
          // Dynamic Background
          if (currentMovie != null)
            Positioned.fill(
              child: ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.transparent, Colors.black],
                    stops: [0.0, 0.4, 1.0],
                  ).createShader(Rect.fromLTRB(0, 0, rect.width, rect.height));
                },
                blendMode: BlendMode.dstIn,
                child: Image.network(
                  currentMovie.poster,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.black),
                ),
              ),
            ),

          // Search Bar Overlay
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1), // Subtle opacity
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withOpacity(0.6),
                  width: 1.2,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onSubmitted: (_) => _searchMovies(),
                decoration: const InputDecoration(
                  hintText: "Search Movie",
                  hintStyle: TextStyle(
                    color: Colors.white70,
                    fontFamily: "SpaceGrotesk",
                  ),
                  prefixIcon: Icon(Icons.search, color: Colors.white70),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontFamily: "SpaceGrotesk",
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),

          // Category Tags (Drama | 12+ | Fantasy) - Centered above carousel
          Positioned(
            top: 240, // Just below search bar area
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTag("Drama"),
                const SizedBox(width: 5),
                _buildTag("12+"),
                const SizedBox(width: 5),
                _buildTag("Fantasy"),
              ],
            ),
          ),

          // Carousel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 320, // Height of carousel area
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentHeroIndex = index;
                });
              },
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double value = 1.0;
                    if (_pageController.position.haveDimensions) {
                      value = _pageController.page! - index;
                      // Stronger scaling effect for "little larger" center
                      // Sides will shrink more
                      value = (1 - (value.abs() * 0.4)).clamp(0.0, 1.0);
                    } else {
                      // Initial state
                      value = index == 0 ? 1.0 : 0.6;
                    }
                    return Center(
                      child: SizedBox(
                        height: Curves.easeOut.transform(value) * 350,
                        width: Curves.easeOut.transform(value) * 230,
                        child: child,
                      ),
                    );
                  },
                  child: _buildHeroCard(movie),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(Movie movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MovieDetailsScreen(imdbID: movie.imdbID),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(movie.poster),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Book Now Button
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                height: 40,
                alignment: Alignment.center,
                color: Colors.transparent, // No background as requested
                child: const Text(
                  "Book Now",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: "SpaceGrotesk",
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        // border: Border.all(color: Colors.white30),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontFamily: "SpaceGrotesk",
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: "SpaceGrotesk",
        ),
      ),
    );
  }

  Widget _buildHorizontalList(List<Movie> movies) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16, top: 16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MovieDetailsScreen(imdbID: movie.imdbID),
                ),
              );
            },
            child: Container(
              width: 240, // Wider for landscape shape in design
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(movie.poster),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                    stops: const [0.6, 1.0],
                  ),
                ),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.all(8),
                // child: Text(
                //   movie.title,
                //   maxLines: 1,
                //   overflow: TextOverflow.ellipsis,
                //   style: const TextStyle(
                //     color: Colors.white,
                //     fontSize: 12,
                //     fontFamily: "SpaceGrotesk",
                //   ),
                // ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingList(List<Movie> movies) {
    // Design shows these as vertical cards or a grid.
    // Let's use a horizontal list but with vertical card aspect ratio for variety,
    // OR a simple vertical list if that matches "Upcoming" better.
    // The design image bottom cut off implies vertical list or grid.
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection:
            Axis.horizontal, // Keeping horizontal for now to fit in scroll view
        padding: const EdgeInsets.only(left: 16, top: 16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MovieDetailsScreen(imdbID: movie.imdbID),
                ),
              );
            },
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        movie.poster,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: Colors.grey[900]),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.9),
                            ],
                            stops: const [0.0, 0.8],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Book Now",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: "SpaceGrotesk",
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
      ),
    );
  }

  Widget _buildMovieCard(Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailsScreen(imdbID: movie.imdbID),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                movie.poster,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: Colors.grey[900]),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                    stops: const [0.0, 0.8],
                  ),
                ),
                child: Text(
                  movie.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: "SpaceGrotesk",
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
