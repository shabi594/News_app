import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart';
import 'model.dart';
import 'webview.dart';
import 'utils.dart';

class Category extends StatefulWidget {
  final String query;
  Category({Key? key, required this.query}) : super(key: key);

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  List<Newsquerymodel> newsModelList = <Newsquerymodel>[];
  bool isLoading = true;
  bool hasError = false;

  Future<void> getTopNews(String query) async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      String url = "";
      // BUG FIX: Home.dart's nav bar passes "Top News" (capital N), but this
      // used to compare against "Top news" (lowercase n). The strings never
      // matched, so tapping that nav item silently fell through to the
      // `everything` endpoint and searched news for the literal phrase
      // "Top News" instead of showing real top headlines. Comparing
      // case-insensitively fixes it regardless of which casing is passed in.
      if (query.trim().toLowerCase() == "top news") {
        url =
        "https://newsapi.org/v2/top-headlines?country=us&category=business&apiKey=c1d273a5d59841cf8443bef68d35c075";
      } else {
        final safeQuery = Uri.encodeQueryComponent(query.trim());
        url =
        "https://newsapi.org/v2/everything?q=$safeQuery&from=${recentFromDate()}&sortBy=publishedAt&apiKey=c1d273a5d59841cf8443bef68d35c075";
      }

      Response response = await get(Uri.parse(url));

      // Guard: setState after the user has already navigated away throws
      // "setState() called after dispose()". Every async callback below
      // checks `mounted` before touching state.
      if (!mounted) return;

      if (response.statusCode != 200) {
        // Surface NewsAPI's own error message so a future failure is
        // debuggable from the console instead of just "hasError = true".
        print("NewsAPI error ${response.statusCode}: ${response.body}");
      }

      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<Newsquerymodel> parsed = [];
        if (data["articles"] != null) {
          for (final element in data["articles"]) {
            try {
              parsed.add(Newsquerymodel.fromMap(element));
            } catch (e) {
              // one malformed article shouldn't take down the whole list
              print("Error parsing news article: $e");
            }
          }
        }
        setState(() {
          newsModelList = parsed;
          hasError = false;
        });
      } else {
        setState(() => hasError = true);
      }
    } catch (e) {
      if (mounted) setState(() => hasError = true);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    getTopNews(widget.query);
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
        onRetry: () => getTopNews(widget.query),
      )
          : newsModelList.isEmpty
          ? EmptyOrErrorState(
        message: "No articles found for \"${widget.query}\".",
        onRetry: () => getTopNews(widget.query),
      )
          : RefreshIndicator(
        onRefresh: () => getTopNews(widget.query),
        child: ListView.builder(
          itemCount: newsModelList.length,
          itemBuilder: (context, index) {
            final item = newsModelList[index];
            return GestureDetector(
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
                  color: Colors.black,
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
                                style: const TextStyle(color: Colors.white, fontSize: 12),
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
      ),
    );
  }
}