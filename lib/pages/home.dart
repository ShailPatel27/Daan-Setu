import 'package:flutter/material.dart';
import 'package:daansetu/pages/events.dart';
import 'package:daansetu/pages/ngos.dart';
import 'package:daansetu/pages/registration.dart';
import 'package:daansetu/pages/schemes.dart';
import 'package:daansetu/pages/donation.dart';
import 'package:daansetu/pages/app_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: appBar(context),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: SizedBox(
          height: 900,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                  bottomRight: Radius.circular(80),
                ),
                child: Container(
                  color: const Color(0xFF0095B5),
                  height: 330,
                ),
              ),
              ClipPath(
                clipper: CustomClipPath(),
                child: Container(
                  color: const Color(0xFF00ABD1),
                  height: 270,
                  width: 140,
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: ClipPath(
                  clipper: CustomClipPath2(),
                  child: Container(
                    color: const Color(0xFF00ABD1),
                    height: 360,
                    width: 160,
                  ),
                ),
              ),
              Positioned(
                top: 200,
                left: MediaQuery.of(context).size.width / 2 - 150,
                child: Container(
                  width: 300,
                  height: 180,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Support Our Cause",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Together we create the special world.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF3D6),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const DonationApp()),
                              );
                            },
                            child: const Text(
                              "Donate Now!",
                              style: TextStyle(
                                color: Color(0xFFFFB800),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 400,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const VolunteerRegistrationPage(
                                        ngoName: '')));
                      },
                      child: const InfoCard(
                        title: "Registeration",
                        subtitle: "Register to NGOs today",
                        imagePath: "assets/images/register.png",
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const EventsPage()));
                      },
                      child: const InfoCard(
                        title: "Events",
                        subtitle: "Watch out ongoing event and participate",
                        imagePath: "assets/images/event.png",
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const Ngos()));
                      },
                      child: const InfoCard(
                        title: "NGOs",
                        subtitle: "List of Associated Organization",
                        imagePath: "assets/images/ngo.png",
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SchemesPage()));
                      },
                      child: const InfoCard(
                        title: "Schemes",
                        subtitle: "Explore our initiatives and programs.",
                        imagePath: "assets/images/schemes.png",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar appBar(BuildContext context) {
    return AppBar(
      title: const Text('Daan Setu'),
      backgroundColor: Colors.transparent,
      centerTitle: true,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
    );
  }
}



class CustomClipPath extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width * -0.0025, size.height * -0.0029);
    path.quadraticBezierTo(size.width * -0.0014, size.height * 0.5411,
        size.width * -0.00025, size.height * 0.6964);
    path.cubicTo(
        size.width * -0.0289,
        size.height * 0.8050,
        size.width * 0.4256,
        size.height * 0.9224,
        size.width * 0.6463,
        size.height * 0.7486);
    path.cubicTo(size.width * 0.7627, size.height * 0.6490, size.width * 0.5868,
        size.height * 0.5566, size.width * 0.6159, size.height * 0.4428);
    path.cubicTo(size.width * 0.6659, size.height * 0.3283, size.width * 0.8816,
        size.height * 0.3186, size.width * 0.9372, size.height * 0.2220);
    path.quadraticBezierTo(size.width * 1.0073, size.height * 0.1018,
        size.width * 0.8586, size.height * -0.0022);
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class CustomClipPath2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.1409, size.height * -0.001);
    path.quadraticBezierTo(size.width * 0.1272, size.height * 0.0249,
        size.width * 0.1225, size.height * 0.1);
    path.cubicTo(size.width * 0.1292, size.height * 0.1769, size.width * 0.2789,
        size.height * 0.266, size.width * 0.4418, size.height * 0.2681);
    path.cubicTo(size.width * 0.5298, size.height * 0.2688, size.width * 0.5661,
        size.height * 0.2696, size.width * 0.6275, size.height * 0.2837);
    path.cubicTo(size.width * 0.6907, size.height * 0.3072, size.width * 0.7441,
        size.height * 0.3339, size.width * 0.7608, size.height * 0.3891);
    path.cubicTo(size.width * 0.7925, size.height * 0.4625, size.width * 0.9592,
        size.height * 0.4814, size.width * 1.0008, size.height * 0.4683);
    path.quadraticBezierTo(
        size.width * 1.0006, size.height * 0.3585, size.width, 0);
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final VoidCallback? onTap;

  const InfoCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
      padding: const EdgeInsets.all(15),
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFFC7EDF5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Image.asset(imagePath, height: 50),
        ],
      ),
    );
  }
}
