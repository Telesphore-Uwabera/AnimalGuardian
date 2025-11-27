import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () {
              // TODO: Navigate to community chat
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Posts'),
                Tab(text: 'Videos'),
                Tab(text: 'Chat'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Posts Tab
                  GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: 4,
                    itemBuilder: (context, index) {
                      final posts = [
                        {
                          'title': 'Crop Rotation Techniques',
                          'subtitle': 'Join the discussion on best practices for crop rotation to enhance soil fertility',
                          'image': '🌾',
                        },
                        {
                          'title': 'Pest Control Meetup',
                          'subtitle': 'Meet local experts and discuss organic pest control methods this Saturday',
                          'image': '🚜',
                        },
                        {
                          'title': 'Organic Vegetables',
                          'subtitle': 'Fresh harvest tips and organic growing techniques for better yield',
                          'image': '🥬',
                        },
                        {
                          'title': 'Farming Innovation',
                          'subtitle': 'Latest farming technology and sustainable agriculture practices',
                          'image': '🌱',
                        },
                      ];
                      
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image Area
                            Expanded(
                              flex: 3,
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.green[200]!,
                                      Colors.green[400]!,
                                    ],
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    posts[index]['image']!,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                            ),
                            // Content Area
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      posts[index]['title']!,
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Expanded(
                                      child: Text(
                                        posts[index]['subtitle']!,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Videos Tab
                  ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      final videos = [
                        {
                          'title': 'Modern Rice Farming',
                          'description': 'Learn modern techniques for rice cultivation and harvesting',
                          'duration': '12:45',
                          'views': '2.5K views',
                        },
                        {
                          'title': 'Organic Pest Control',
                          'description': 'Natural methods to protect your crops from pests',
                          'duration': '8:32',
                          'views': '1.8K views',
                        },
                        {
                          'title': 'Soil Preparation Tips',
                          'description': 'Essential steps for preparing soil for planting season',
                          'duration': '15:20',
                          'views': '3.2K views',
                        },
                      ];
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Video Thumbnail
                              Container(
                                width: 100,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Icon(
                                        Icons.agriculture,
                                        size: 30,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const Center(
                                      child: Icon(
                                        Icons.play_circle_filled,
                                        size: 40,
                                        color: Colors.red,
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                        child: Text(
                                          videos[index]['duration']!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Video Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      videos[index]['title']!,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      videos[index]['description']!,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      videos[index]['views']!,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Chat Tab
                  ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      final chats = [
                        {'name': 'Latur Kisan Vibhag', 'message': 'Please, Upload your document...', 'time': '21/11/21'},
                        {'name': 'Ner Kisan Vibhag', 'message': 'Photo', 'time': '21/11/21'},
                        {'name': 'Latur Kisan Vibhag', 'message': 'Please, Upload your document...', 'time': '21/11/21'},
                        {'name': 'Ner Kisan Vibhag', 'message': 'Photo', 'time': '21/11/21'},
                        {'name': 'Latur Kisan Vibhag', 'message': 'Please, Upload your document...', 'time': '21/11/21'},
                        {'name': 'Ner Kisan Vibhag', 'message': 'Photo', 'time': '21/11/21'},
                      ];
                      
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: index % 2 == 0 ? Colors.green[200] : Colors.orange[200],
                          child: Icon(
                            index % 2 == 0 ? Icons.agriculture : Icons.person,
                            color: index % 2 == 0 ? Colors.green[700] : Colors.orange[700],
                          ),
                        ),
                        title: Text(
                          chats[index]['name']!,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            if (chats[index]['message'] == 'Photo') 
                              Icon(Icons.photo, size: 16, color: Colors.green[600])
                            else
                              Icon(Icons.check_circle, size: 16, color: Colors.green[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                chats[index]['message']!,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              chats[index]['time']!,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.chevron_right,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          // TODO: Navigate to chat
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Create new post
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Placeholder screens for community features
class CommunityChatScreen extends ConsumerWidget {
  const CommunityChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Chat'),
      ),
      body: const Center(
        child: Text('Community Chat Screen - Coming Soon'),
      ),
    );
  }
}

class CommunityPostScreen extends ConsumerWidget {
  const CommunityPostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
      ),
      body: const Center(
        child: Text('Create Post Screen - Coming Soon'),
      ),
    );
  }
}

class CommunityVideoScreen extends ConsumerWidget {
  const CommunityVideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Videos'),
      ),
      body: const Center(
        child: Text('Community Videos Screen - Coming Soon'),
      ),
    );
  }
}
