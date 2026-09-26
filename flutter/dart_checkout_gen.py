def generate_checkouts():
    print("const Map<int, List<String>> checkouts = {")
    out = {}
    
    # Simple checkouts
    singles = [i for i in range(1, 21)] + [25]
    doubles = [(i*2, "D" + str(i)) for i in range(1, 21)] + [(50, "BULL")]
    trebles = [(i*3, "T" + str(i)) for i in range(1, 21)]

    # 1 dart (if even or bull, can checkout)
    for v, n in doubles:
        if v not in out:
            out[v] = [n]

    # 2 darts checkout
    for v2, n2 in doubles:
        # single + double
        for s in singles:
            v_t = v2 + s
            if v_t not in out:
                if s == 25:
                    out[v_t] = ["25", n2]
                else:
                    out[v_t] = ["S" + str(s), n2]
        # double + double (if no single works, though unusual, skip)
        # treble + double
        for v3, n3 in trebles:
            v_t = v2 + v3
            if v_t not in out:
                out[v_t] = [n3, n2]
                
    # 3 darts checkout
    for v2, n2 in doubles:
        # T + T + D
        for v3a, n3a in trebles:
            for v3b, n3b in trebles:
                v_t = v2 + v3a + v3b
                if v_t not in out and v_t <= 170:
                    out[v_t] = [n3a, n3b, n2]

    # add to missing up to 170
    for i in range(2, 171):
        if i in out:
            import json
            print(f"  {i}: {json.dumps(out[i])},")

    print("};")

generate_checkouts()
