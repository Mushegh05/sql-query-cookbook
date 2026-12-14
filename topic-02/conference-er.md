# Conference database: ER diagram

```mermaid
erDiagram
    ROOM ||--o{ TALK : has
    SPEAKER ||--o{ SPEAKER_TALK : gives
    TALK ||--|{ SPEAKER_TALK : has
    ATTENDEE ||--o{ REGISTRATION : registers
    TALK ||--o{ REGISTRATION : has
    ATTENDEE ||--o| BADGE : has

    ROOM {
        int room_id PK
        string name
        int seating_capacity
        int floor_number
    }
    TALK{
        int talk_id PK
        string title
        timestamp starts_at
        int duration_minutes
        int room_id FK
    }
    SPEAKER{
        int speaker_id PK
        string full_name
        string email UK
        string bio "optional"
    }
    SPEAKER_TALK{
        int speaker_id PK, FK
        int talk_id PK, FK
    }
    ATTENDEE{
        int attendee_id PK
        string full_name
        string email UK
    }
    REGISTRATION{
        int attendee_id PK, FK
        int talk_id PK, FK
        timestamp registration_date
        boolean attended_status
    }
    BADGE{
        int badge_id PK
        string code UK
        string color
        int attendee_id UK, FK
    }
    ```