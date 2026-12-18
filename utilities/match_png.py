#!/usr/bin/env python
from PIL import Image
import sys
import numpy as np

# take three command line arguments: image1, image2, and threshold (optional, default 99.0)

image1 = sys.argv[1]
image2 = sys.argv[2]
threshold = float(sys.argv[3]) if len(sys.argv) > 3 else 99.0

im1 = Image.open(image1) # Can be many different formats.
pix1 = im1.load()
imsize1 = im1.size


im2 = Image.open(image2) # Can be many different formats.
pix2 = im2.load()
imsize2 = im2.size

if imsize1 == imsize2:
    match = False
    # vectorized pixel-by-pixel comparison (same result as comparing pix1[x, y] == pix2[x, y]
    # for every pixel, but ~100x faster than a Python loop over ~1M pixels)
    arr1 = np.asarray(im1)
    arr2 = np.asarray(im2)
    if arr1.shape != arr2.shape:
        # different channel counts (e.g. RGBA vs RGB): no pixel tuples can be equal
        count = 0
    else:
        equal = arr1 == arr2
        if equal.ndim == 3:
            equal = equal.all(axis=2)
        count = int(equal.sum())

    imsize = imsize1[0]*imsize1[1]
    match_rate = count/imsize*100.0        
    if match_rate < threshold:
        match = False
    else:
        match = True

    if match == True:
        print(f"identical: match rate {match_rate}% > threshold {threshold}%. {imsize-count}/{imsize} not matched.")
    else:
        print(f"different: match rate {match_rate}% < threshold {threshold}%. {imsize-count}/{imsize} not matched.")        
else:
    #print(f"found imsize mismatch: {imsize1} vs {imsize2}")
    print(f"different: found imsize mismatch: {imsize1} vs {imsize2}")