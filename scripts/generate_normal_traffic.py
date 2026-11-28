from traffic_common import parser, run_scenarios

if __name__ == '__main__':
    args = parser('Generate 12 bounded normal requests against localhost:8080').parse_args()
    run_scenarios([{'id': 'normal', 'paths': ['/', '/about', '/contact', '/login'],
                    'repeat': 3, 'expected_detection': []}], args)
