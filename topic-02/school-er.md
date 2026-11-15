# School database: ER diagram

```mermaid
erDiagram
    TEACHER ||--o{ COURSE : teaches
    STUDENT ||--o{ ENROLLMENT : makes
    COURSE  ||--o{ ENROLLMENT : receives

    TEACHER {
        int teacher_id PK
        string full_name
        string email UK
    }
    COURSE {
        int course_id PK
        string title
        int credits
        int teacher_id FK
    }
    STUDENT {
        int student_id PK
        string full_name
        string email UK
    }
    ENROLLMENT {
        int student_id PK, FK
        int course_id PK, FK
        date enrolled_on
        int grade
    }
```