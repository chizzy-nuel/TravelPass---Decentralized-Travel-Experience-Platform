# TravelPass - Decentralized Travel Experience Platform

A blockchain-based travel platform built on Stacks that revolutionizes how travelers discover destinations, share experiences, book itineraries, and connect with local guides while earning rewards.

## Overview

TravelPass combines blockchain technology with travel passion to create a decentralized ecosystem where travelers can:
- Discover and add travel destinations worldwide
- Check in at destinations and track their journeys
- Share detailed travel experiences and reviews
- Create and book custom travel itineraries
- Offer and book local guide services
- Earn TravelPass Journey Tokens (TPJ) for contributions
- Unlock travel milestones and achievements

## Core Features

### 🌍 Destination Management
- **Add Destinations**: Contribute new travel destinations with detailed information
- **Categorization**: Organize by type (urban, nature, beach, mountain, cultural)
- **Geolocation**: Store coordinates for precise location tracking
- **Statistics**: Automatic tracking of visitors, ratings, and reviews
- **Verification System**: Admin-verified destinations for quality assurance

### 👤 Traveler Profiles
- **Traveler Types**: Explorer, Adventurer, Backpacker, Luxury, Business
- **Progressive Leveling**: 10-level ranking system based on activities
- **Comprehensive Stats**: Countries visited, reviews written, check-ins, guide sessions
- **Reputation Score**: Dynamic scoring system rewarding quality contributions
- **Activity Tracking**: Join date and last activity timestamps

### ✅ Check-in System
- **Destination Check-ins**: Log visits to destinations you've explored
- **Stay Details**: Record duration, travel companions, and experience ratings
- **Personal Notes**: Add custom notes about your experience
- **One-Time Check-ins**: Prevent duplicate check-ins per destination
- **Automatic Updates**: Contributes to destination statistics and your profile

### 📝 Experience Sharing
- **Multiple Types**: Reviews, guides, tips, and stories
- **Detailed Content**: Up to 512 characters for rich storytelling
- **Photo Support**: Track number of photos shared
- **Rating System**: 1-100 scale for nuanced feedback
- **Helpful Votes**: Community can vote experiences as helpful
- **Photo Bonuses**: Extra rewards for detailed reviews with 3+ photos

### 🗺️ Travel Itineraries
- **Custom Trip Planning**: Create detailed multi-destination itineraries
- **Budget Categories**: Budget, mid-range, and luxury options
- **Trip Types**: Solo, couple, family, and group travel
- **Difficulty Ratings**: 1-5 scale for trip complexity
- **Booking System**: Other travelers can book your itineraries
- **Level Requirements**: Must be level 3+ to create itineraries

### 🎒 Local Guide Services
- **Offer Expertise**: Provide local guide services at destinations you know well
- **Detailed Profiles**: Service descriptions, specialties, and languages
- **Flexible Pricing**: Set your own hourly rates
- **Booking Management**: Track guide session bookings and completions
- **Rating System**: Build reputation through client ratings
- **Requirements**: 150+ reputation score and 10+ check-ins to become a guide

### 🏆 Milestones & Achievements
- **World Explorer**: Visit 10+ countries
- **Review Master**: Write 50+ reviews
- **Travel Guru**: Complete 100+ check-ins
- **Local Guide**: Complete 20+ guide sessions
- **Token Rewards**: Earn 22 TPJ per milestone claimed
- **One-Time Claims**: Each milestone can only be claimed once

### 🎯 Destination Categories
Five pre-defined categories with unique characteristics:
- **City Exploration** (Urban): 15 points, difficulty 2
- **Nature Hiking** (Nature): 25 points, difficulty 4
- **Beach Relaxation** (Beach): 10 points, difficulty 1
- **Mountain Climbing** (Mountain): 30 points, difficulty 5
- **Cultural Immersion** (Cultural): 20 points, difficulty 3

## Token Economics

### TravelPass Journey Token (TPJ)
- **Symbol**: TPJ
- **Decimals**: 6
- **Max Supply**: 300,000 TPJ
- **Purpose**: Reward travel contributions and enable platform economy

### Reward Structure
| Activity | Reward Amount |
|----------|---------------|
| Travel Milestone | 22 TPJ |
| Guide Session (per hour) | 12 TPJ |
| Guide Service Completion | 18 TPJ |
| Review/Experience | 3 TPJ |
| Check-in | 1.5 TPJ |
| Photo Bonus (3+ photos) | 1 TPJ |

### Reputation System
Earn reputation points through activities:
- Destination addition: +10 points
- Check-in: +5 points
- Experience sharing: +8 points
- Guide session: +rating/10 points
- Starting reputation: 100 points

## Smart Contract Architecture

### Data Maps
- **traveler-profiles**: User profiles with travel statistics
- **travel-destinations**: Global destination registry
- **destination-categories**: Category definitions with difficulty levels
- **travel-experiences**: User-generated content and reviews
- **destination-checkins**: Individual check-in records
- **travel-itineraries**: Custom trip plans
- **itinerary-bookings**: Bookings for published itineraries
- **guide-services**: Local guide service offerings
- **guide-bookings**: Guide session bookings
- **travel-challenges**: Personal travel challenges (future use)
- **travel-milestones**: Achievement tracking
- **token-balances**: TPJ token holdings

### Key Public Functions

#### Destination Operations
```clarity
(add-destination name country city category description coordinates)
(checkin-destination destination-id stay-duration companions rating notes)
(share-experience destination-id title type content rating photos-count)
```

#### Itinerary Management
```clarity
(create-itinerary title description duration budget destinations-count trip-type difficulty)
(book-itinerary trip-id travel-date group-size)
```

#### Guide Services
```clarity
(offer-guide-service destination-id title description specialties hourly-rate languages)
(book-guide-service guide destination-id service-date duration-hours)
(complete-guide-session client booking-id client-rating)
```

#### Profile & Achievements
```clarity
(update-profile new-username new-traveler-type)
(claim-travel-milestone milestone)
```

#### Token Operations
```clarity
(get-balance user)
(get-total-supply)
```

### Read-Only Functions
- `get-traveler-profile`: Retrieve user profile
- `get-travel-destination`: Fetch destination details
- `get-travel-experience`: Access experience content
- `get-destination-checkin`: View check-in record
- `get-travel-itinerary`: Itinerary details
- `get-guide-service`: Guide service information
- `get-travel-milestone`: Milestone achievement data

### Admin Functions
```clarity
(verify-destination destination-id)
(add-destination-category category type visit-points difficulty)
(init-destination-categories)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Admin-only operation |
| u101 | err-not-found | Resource doesn't exist |
| u102 | err-already-exists | Duplicate resource |
| u103 | err-unauthorized | Insufficient permissions |
| u104 | err-invalid-input | Invalid parameters |
| u105 | err-insufficient-tokens | Not enough TPJ balance |

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees

### Initialization
Deploy and initialize destination categories:
```clarity
(contract-call? .travelpass init-destination-categories)
```

### Creating Your Profile
Profile is auto-created on first interaction. Update it:
```clarity
(contract-call? .travelpass update-profile "GlobalTraveler" "adventurer")
```

### Adding Your First Destination
```clarity
(contract-call? .travelpass add-destination 
  "Santorini Sunset Point"
  "Greece"
  "Santorini"
  "beach-relaxation"
  "Stunning sunset views over the Aegean Sea with white-washed buildings"
  "36.3932,25.4615"
)
```

### Checking In
```clarity
(contract-call? .travelpass checkin-destination 
  u1              ;; destination-id
  u7              ;; stay-duration (7 days)
  u2              ;; travel-companions
  u95             ;; experience-rating (95/100)
  "Amazing experience! Highly recommend sunset viewing at Oia."
)
```

### Sharing an Experience
```clarity
(contract-call? .travelpass share-experience
  u1              ;; destination-id
  "Best Sunset Spots in Santorini"
  "guide"
  "Top 5 locations: 1) Oia Castle 2) Imerovigli 3) Akrotiri Lighthouse 4) Pyrgos 5) Skaros Rock. Visit 2 hours before sunset for best spots."
  u98             ;; rating (98/100)
  u8              ;; photos-count (bonus eligible!)
)
```

## Use Cases

### For Travelers
- Document your journey across destinations
- Share experiences and help others plan trips
- Earn tokens for contributions
- Discover verified destinations
- Book curated itineraries from experienced travelers

### For Travel Bloggers
- Monetize travel content through token rewards
- Build reputation in the travel community
- Create comprehensive travel guides
- Track engagement through helpful votes
- Offer premium itineraries

### For Local Guides
- Offer expertise at familiar destinations
- Set flexible pricing for services
- Build client base through ratings
- Earn tokens per session hour
- Establish credibility with reputation scores

### For Trip Planners
- Create detailed itineraries for others
- Earn recognition for bookings
- Share insider knowledge
- Build portfolio of trips
- Help travelers with similar preferences

### For Tourism Boards
- Add official destinations
- Verify popular locations
- Track destination popularity
- Engage with traveler community
- Monitor destination ratings

## Security Features

### Access Controls
- Admin verification for destinations
- Check-in prevention for duplicates
- Self-booking prevention for itineraries and guides
- Experience sharing requires prior check-in
- Guide requirements: 150+ reputation, 10+ check-ins
- Itinerary creation requires level 3+

### Input Validation
- All string lengths validated
- Rating ranges enforced (1-100)
- Difficulty levels checked (1-5)
- Future date validation for bookings
- Positive value requirements for durations and counts

### Economic Security
- Max supply cap enforcement
- Token minting limits
- Milestone one-time claims
- Booking status tracking

## Roadmap

### Phase 1 (Current)
- ✅ Core destination management
- ✅ Check-in and experience sharing
- ✅ Token rewards system
- ✅ Guide marketplace
- ✅ Milestone achievements

### Phase 2 (Planned)
- Travel challenges system activation
- Social features (following travelers)
- Advanced search and filtering
- Destination recommendations
- Review verification system

### Phase 3 (Future)
- NFT travel badges for milestones
- DAO governance for platform decisions
- Integration with travel booking APIs
- Multi-language support
- Mobile app with offline capabilities
- Travel insurance integration

## Advanced Features

### Smart Itinerary Booking
- Prevents creator from booking own itinerary
- Tracks booking status (booked, completed, cancelled)
- Group size management
- Future date validation
- Feedback system integration

### Guide Session Management
- Hourly rate flexibility
- Multi-language support
- Specialty tags for expertise
- Automatic cost calculation
- Rating-based reputation updates
- Session completion verification

### Milestone Progression
Four tracked milestones:
1. **world-explorer-10**: Visit 10 countries
2. **review-master-50**: Write 50 reviews
3. **travel-guru-100**: Complete 100 check-ins
4. **local-guide-20**: Complete 20 guide sessions

## Best Practices

### For Travelers
- Check in at destinations before sharing experiences
- Provide detailed, helpful content in reviews
- Add photos for bonus rewards
- Rate experiences honestly
- Update profile with accurate traveler type

### For Guides
- Build reputation through quality check-ins first
- Offer competitive hourly rates
- List all languages you speak
- Highlight unique specialties
- Complete sessions professionally for high ratings

### For Itinerary Creators
- Reach level 3 before creating itineraries
- Provide comprehensive descriptions
- Set realistic difficulty levels
- Include accurate duration estimates
- Target specific budget ranges

## Contributing

Areas for community contribution:
- New destination categories
- Enhanced milestone system
- Recommendation algorithms
- UI/UX improvements
- Integration plugins

## Support

- Documentation: [docs.travelpass.io]
- Discord: [Join our community]
- Twitter: [@TravelPassHQ]
- Email: support@travelpass.io

## License

MIT License

## Acknowledgments

Built on Stacks blockchain for true decentralization. Special thanks to the global travel community for inspiring this platform.

---

**Travel. Share. Earn. Explore.** ✈️🌍
