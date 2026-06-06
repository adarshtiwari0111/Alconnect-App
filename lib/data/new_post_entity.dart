import 'package:alconnect/models/post/post_model.dart';

List<PostModel> postListData = [
  PostModel(
    id: 1,
    userId: "u1",
    username: "John Doe",
    headline:
        "Full-Stack Flutter Developer, Firebase Expert | Youtuber | Blogger",
    description:
        "Some common mistakes that flutter developer make while learning flutter.",
    postImages: ["post_image_1.jpg", "post_image_2.jpg", "post_image_3.jpg"],
    userPhotoUrl: "profile_1.jpeg",
    tags: [
      "#code",
      "#flutterdevelopment",
      "#flutterui",
      "#fluttermafia",
      "#fullstackdeveloper",
      "#fluttercode",
      "#iosdeveloper"
    ],
    likes: 5,
    loves: 2,
    claps: 1,
    totalComments: 10,
    createdAt: DateTime.now(),
  ),
  PostModel(
    id: 2,
    userId: "u2",
    username: "Doug Stevenson",
    headline: "MERN-STACK Developer, REST APIs | Entrepreneur | Blogger",
    description:
        "Look at this javascript code I don't believe it what kind of people are living in this world haha",
    userPhotoUrl: "profile_1.jpeg",
    postImages: ["post_image_2.jpg"],
    tags: [
      "#javascript",
      "#mernstackdev",
      "#development",
      "#developers",
      "#html",
      "#css",
      "#laravel"
    ],
    likes: 10,
    loves: 3,
    claps: 2,
    totalComments: 44,
    createdAt: DateTime.now(),
  ),
  PostModel(
    id: 3,
    userId: "u3",
    username: "Carig C. Watson",
    headline: "Software Developer at Google #GDE",
    description:
        "Hey Folks! Google Devs. just released this new feature in Search Engine check it out.",
    userPhotoUrl: "profile_1.jpeg",
    postImages: [
      "post_image_5.jpg",
      "post_image_2.jpg",
      "post_image_3.jpg",
      "post_image_1.jpg",
      "post_image_4.jpg"
    ],
    tags: [
      "#gde",
      "#googledevexpert",
      "#iosdevelopment",
      "#android",
      "#androidsummit",
      "#googlestudentsclub",
      "#growwithgoogle"
    ],
    likes: 111,
    loves: 25,
    claps: 10,
    totalComments: 12,
    createdAt: DateTime.now(),
  ),
  PostModel(
    id: 4,
    userId: "u4",
    username: "Diana Joe",
    headline: "UX/UI Researcher | Product Manager at IBM",
    userPhotoUrl: "profile_1.jpeg",
    description:
        "Just look at this! this man lost control and he's trying to find peace but unfortunately he's unable to find.",
    postImages: ["post_image_1.jpg", "post_image_5.jpg", "post_image_2.jpg"],
    tags: [
      "#gde",
      "#googledevexpert",
      "#iosdevelopment",
      "#android",
      "#androidsummit",
      "#googlestudentsclub",
      "#growwithgoogle"
    ],
    likes: 4,
    loves: 1,
    claps: 2,
    totalComments: 8,
    createdAt: DateTime.now(),
  ),
  PostModel(
    id: 5,
    userId: "u5",
    username: "Alexander Graham Bell",
    headline: "Inventor | Developer | Mobile Founder",
    description:
        "What's up people Look at this Alexander got something new to show you.",
    postImages: ["post_image_5.jpg"],
    userPhotoUrl: "profile_1.jpeg",
    tags: [
      "#gde",
      "#googledevexpert",
      "#iosdevelopment",
      "#android",
      "#androidsummit",
      "#googlestudentsclub",
      "#growwithgoogle"
    ],
    likes: 4,
    loves: 1,
    claps: 2,
    totalComments: 8,
    createdAt: DateTime.now(),
  ),
];
