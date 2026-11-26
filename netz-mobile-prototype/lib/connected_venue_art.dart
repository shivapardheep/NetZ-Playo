part of 'connected.dart';

class VenueArtHeader extends StatelessWidget {
  const VenueArtHeader({super.key, this.booking = false});
  final bool booking;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(MobileSize.gutter),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      border: Border.all(color: Z.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 16, height: 2, color: Z.blue),
            const SizedBox(width: 8),
            Text(
              booking ? 'Court booking' : 'Venues',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Z.blue,
              ),
            ),
          ],
        ),
        Z.small,
        LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              Expanded(
                child: Text(
                  booking ? 'Choose a court\nand time' : 'Indoor courts\nin Bengaluru',
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.12,
                    letterSpacing: -.4,
                    fontWeight: FontWeight.w600,
                    color: Z.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: (box.maxWidth * .34).clamp(90.0, 136.0),
                child: HomeArt(
                  booking
                      ? 'assets/venue-indoor-3d.png'
                      : 'assets/home-court-3d.png',
                ),
              ),
            ],
          ),
        ),
        Z.small,
        Text(
          booking
              ? 'Select a date, court, and open hour'
              : 'Browse local indoor badminton venues',
          style: const TextStyle(
            fontSize: 12,
            height: 1.45,
            color: Z.muted,
          ),
        ),
      ],
    ),
  );
}
