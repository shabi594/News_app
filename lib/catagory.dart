import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart';
import 'model.dart';
import 'webview.dart';

class Category extends StatefulWidget {
  final String query;
  Category({Key? key, required this.query}) : super(key: key);

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  List<Newsquerymodel> newsModelList = <Newsquerymodel>[];
  bool isLoading = true;

  Future<void> getTopNews(String query) async {
    try {
      String url = "";
      if (query == "Top news") {
        url = "https://newsapi.org/v2/top-headlines?country=us&category=business&apiKey=c1d273a5d59841cf8443bef68d35c075";
      } else {
        url = "https://newsapi.org/v2/everything?q=$query&from=2025-06-08&sortBy=publishedAt&apiKey=c1d273a5d59841cf8443bef68d35c075";
      }

      Response response = await get(Uri.parse(url));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          if (data["articles"] != null) {
            newsModelList = []; // Clear previous list to avoid duplicates
            data["articles"].forEach((element) {
              try {
                Newsquerymodel newsquerymodel = Newsquerymodel.fromMap(element);
                newsModelList.add(newsquerymodel);
              } catch (e) {
                print("Error parsing news article: $e");
              }
            });
          } else {
            print("No articles found");
          }
        });
      } else {
        print("Failed to fetch news ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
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
      backgroundColor: Colors.black, // Set black background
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
          : ListView.builder(
        itemCount: newsModelList.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              print("Opening URL: ${newsModelList[index].newsUrl}");
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Webview(initialUrl: newsModelList[index].newsUrl),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Card(
                color: Colors.black, // Make the card background black
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 1.0,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        newsModelList[index].newsimg,
                        fit: BoxFit.cover,
                        height: 200,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/placeholder.jpg',
                            fit: BoxFit.cover,
                            height: 200,
                            width: double.infinity,
                          );
                        },
                      ),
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
                              newsModelList[index].newshead,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              newsModelList[index].newsdep.length > 50
                                  ? "${newsModelList[index].newsdep.substring(0, 55)}...."
                                  : newsModelList[index].newsdep,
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
    );
  }
}
