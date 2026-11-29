
def test_register_valid_donor(client):
    response = client.post(
        "/api/donors",
        json={
            "name": "Ravi",
            "age": 23,
            "gender": "male",
            "blood_group": "O+",
            "phone": "9876543210",
            "email": "ravi@example.com",
            "city": "Vijayawada",
            "address": "MG Road, Vijayawada",
            "availability": True
        }
    )

    assert response.status_code == 201
    data = response.get_json()
    assert data["status"] == "success"
    assert data["message"] == "Donor registered successfully"


def test_register_invalid_blood_group(client):
    response = client.post(
        "/api/donors",
        json={
            "name": "Ravi",
            "age": 23,
            "gender": "male",
            "blood_group": "X+",
            "phone": "9876543210",
            "email": "ravi@example.com",
            "city": "Vijayawada",
            "address": "MG Road, Vijayawada",
            "availability": True
        }
    )

    assert response.status_code == 400
    data = response.get_json()
    assert data["message"] == "Invalid blood group"


def test_search_donors_by_blood_group_and_city(client):

    # Register first donor
    client.post(
        "/api/donors",
        json={
            "name": "Ravi",
            "age": 23,
            "gender": "male",
            "blood_group": "O+",
            "phone": "9876543210",
            "email": "ravi@example.com",
            "city": "Vijayawada",
            "address": "MG Road, Vijayawada",
            "availability": True
        }
    )

    # Register second donor
    client.post(
        "/api/donors",
        json={
            "name": "Priya",
            "age": 25,
            "gender": "female",
            "blood_group": "A+",
            "phone": "9876543211",
            "email": "priya@example.com",
            "city": "Guntur",
            "address": "Main Road, Guntur",
            "availability": False
        }
    )

    response = client.get(
        "/api/donors",
        query_string={
            "blood_group": "O+",
            "city": "Vijayawada"
        }
    )

    assert response.status_code == 200

    data = response.get_json()

    assert data["total_donors"] == 1
    assert data["donors"][0]["name"] == "Ravi"

    # Private information must not appear in public search
    assert "phone" not in data["donors"][0]
    assert "email" not in data["donors"][0]
    assert "address" not in data["donors"][0]


def test_search_no_matching_donors(client):
    response = client.get(
        "/api/donors",
        query_string={
            "blood_group": "O+",
            "city": "Hyderabad"
        }
    )

    assert response.status_code == 200

    data = response.get_json()

    assert data["total_donors"] == 0
    assert data["donors"] == []