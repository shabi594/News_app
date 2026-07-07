import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:my_app/model.dart';
import 'package:http/http.dart';
import 'package:my_app/catagory.dart' as myCategory;
import 'webview.dart';
import 'utils.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController searchController = TextEditingController();
  List<Newsquerymodel> newsModelList = <Newsquerymodel>[];
  List<Newsquerymodel> newsModelListCarousel = <Newsquerymodel>[];
  final List<String> navbaritems = [
    "Top News",
    "Pakistan",
    "World",
    "Finance",
    "Health"
  ];

  bool isLoading = true;
  bool hasError = false;

  Future<List<Newsquerymodel>> _fetchByQuery(String query) async {
    final String url =
        "https://newsapi.org/v2/everything?q=${Uri.encodeQueryComponent(query)}&from=${recentFromDate()}&sortBy=publishedAt&apiKey=c1d273a5d59841cf8443bef68d35c075";

    final response = await get(Uri.parse(url));
    if (response.statusCode != 200) {
      // Surface NewsAPI's own error message (e.g. "apiKeyInvalid",
      // "rateLimited", "parameterInvalid") instead of a generic failure —
      // this is what you'd see printed in the debug console.
      print("NewsAPI error ${response.statusCode}: ${response.body}");
      throw Exception("Failed to fetch news (${response.statusCode})");
    }
    final data = jsonDecode(response.body);
    final List<Newsquerymodel> result = [];
    if (data["articles"] != null) {
      for (final element in data["articles"]) {
        try {
          result.add(Newsquerymodel.fromMap(element));
        } catch (e) {
          print("Error parsing news article: $e");
        }
      }
    }
    return result;
  }

  Future<void> _loadAll() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      // BUG FIX: the original code fired two independent requests, each
      // setting isLoading = false in its own `finally`. Whichever request
      // finished FIRST would flip isLoading to false and reveal the page
      // with only half the data loaded (e.g. carousel empty, list populated,
      // or vice versa), then silently pop the other section in afterwards.
      // Future.wait loads both before the loading spinner goes away.
      final results = await Future.wait([
        _fetchByQuery("World"),
        _fetchByQuery("Pakistan"),
      ]);

      if (!mounted) return;
      setState(() {
        newsModelList = results[0];
        newsModelListCarousel = results[1];
      });
    } catch (e) {
      if (mounted) setState(() => hasError = true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _goToCategory(String query) {
    final trimmed = query.trim();
    // BUG FIX: the original blank check was
    //   searchController.text.replaceAll("", "") == " "
    // replaceAll with an empty pattern is a no-op (it doesn't strip
    // anything), so that condition could basically never be true and a
    // blank search would still be submitted to NewsAPI (which errors on an
    // empty `q` parameter). A plain trim().isEmpty check actually works.
    if (trimmed.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => myCategory.Category(query: trimmed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: "News",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: " app",
                style: TextStyle(
                  color: Colors.yellow,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : hasError
          ? EmptyOrErrorState(
        message: "Couldn't load news. Check your connection and try again.",
        onRetry: _loadAll,
      )
          : RefreshIndicator(
        onRefresh: _loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            color: Colors.black,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _goToCategory(searchController.text),
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(0, 0, 7, 0),
                          child: const Icon(
                            Icons.search,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _goToCategory,
                          decoration: const InputDecoration(
                            hintText: "Search the news",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Horizontal, Scrollable Navbar
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: navbaritems.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  myCategory.Category(query: navbaritems[index]),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Center(
                            child: Text(
                              navbaritems[index],
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Carousel Slider
                if (newsModelListCarousel.isNotEmpty)
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 200,
                      autoPlay: true,
                      enlargeCenterPage: true,
                    ),
                    items: newsModelListCarousel.map((instance) {
                      return Builder(
                        builder: (BuildContext context) {
                          return InkWell(
                            onTap: () {
                              if (instance.newsUrl.isEmpty) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      Webview(initialUrl: instance.newsUrl),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 15),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      // BUG FIX: this Image.network used to have no
                                      // errorBuilder at all, so a dead/null image URL
                                      // (very common from NewsAPI) rendered Flutter's
                                      // raw red error box right in the carousel.
                                      child: NewsImage(url: instance.newsimg),
                                    ),
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.black12.withOpacity(0),
                                              Colors.black,
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 5, vertical: 10),
                                          child: Text(
                                            instance.newshead,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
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
                    }).toList(),
                  ),

                Container(
                  margin: const EdgeInsets.fromLTRB(15, 25, 0, 0),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "LATEST NEWS",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 29, color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // News List
                newsModelList.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    "No articles found.",
                    style: TextStyle(color: Colors.white70),
                  ),
                )
                    : ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: newsModelList.length,
                  itemBuilder: (context, index) {
                    final item = newsModelList[index];
                    return InkWell(
                      onTap: () {
                        if (item.newsUrl.isEmpty) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Webview(initialUrl: item.newsUrl),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 1.0,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: NewsImage(url: item.newsimg),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.black12.withOpacity(0),
                                        Colors.black,
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                  padding: const EdgeInsets.fromLTRB(15, 15, 10, 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.newshead,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        safeTruncate(item.newsdep),
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 12),
                                      ),
                                    ],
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}