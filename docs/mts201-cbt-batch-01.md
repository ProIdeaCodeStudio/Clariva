# MTS 201 — CBT pilot batch 01 (draft content)

**Course:** MTS 201  
**Academic level:** 200  
**Semester:** 1  
**Department:** unrestricted / general course  
**Provenance:** AI_GENERATED  
**Publication state:** draft only — not imported into production

These are original practice questions, not copied from the supplied pretest or presented as official NUC questions. This first batch is limited to numerical root-finding and introductory Laplace transforms. Interpolation, Z-transforms and Fourier topics are reserved for later batches after their source coverage is checked.

## Question 01 — Laplace transform of a constant
**Difficulty:** easy

For (t\geq 0), what is the Laplace transform of (f(t)=6)?

A. \(\frac{6}{s}\), for \(s>0\)  
B. \(\frac{1}{s+6}\), for \(s>-6\)  
C. \(\frac{s}{6}\)  
D. \(\frac{6}{s^2}\)

**Correct option:** A

**Explanation:** By the standard transform \(\mathcal L\{k\}=k/s\), the result is \(6/s\), with convergence for \(s>0\).

## Question 02 — Exponential transform and convergence
**Difficulty:** easy

What is \(\mathcal L\{e^{4t}\}\)?

A. \(\frac{1}{s+4}\), for \(s>-4\)  
B. \(\frac{1}{s-4}\), for \(s>4\)  
C. \(\frac{4}{s-1}\), for \(s>1\)  
D. \(\frac{1}{s^2-16}\), for \(s>4\)

**Correct option:** B

**Explanation:** The standard result is \(\mathcal L\{e^{at}\}=1/(s-a)\), valid for \(s>a\). Setting \(a=4\) gives \(1/(s-4)\), for \(s>4\).

## Question 03 — Transform of a power of time
**Difficulty:** medium

Evaluate \(\mathcal L\{t^2\}\).

A. \(\frac{1}{s^2}\)  
B. \(\frac{2}{s^2}\)  
C. \(\frac{2}{s^3}\)  
D. \(\frac{6}{s^3}\)

**Correct option:** C

**Explanation:** For a non-negative integer \(n\), \(\mathcal L\{t^n\}=n!/s^{n+1}\). With \(n=2\), this is \(2!/s^3=2/s^3\).

## Question 04 — Transform of a sine function
**Difficulty:** medium

Find \(\mathcal L\{\sin 3t\}\).

A. \(\frac{s}{s^2+9}\)  
B. \(\frac{3}{s^2+9}\)  
C. \(\frac{3}{s^2-9}\)  
D. \(\frac{1}{s^2+3}\)

**Correct option:** B

**Explanation:** The standard result is \(\mathcal L\{\sin at\}=a/(s^2+a^2)\). Substituting \(a=3\) gives \(3/(s^2+9)\).

## Question 05 — Inverse Laplace transform
**Difficulty:** medium

Determine \(\mathcal L^{-1}\left\{\frac{5}{s+2}\right\}\).

A. \(5e^{2t}\)  
B. \(e^{-2t}/5\)  
C. \(5e^{-2t}\)  
D. \(2e^{-5t}\)

**Correct option:** C

**Explanation:** Since \(\mathcal L\{e^{-at}\}=1/(s+a)\), multiplying by 5 gives \(5e^{-2t}\).

## Question 06 — First bisection midpoint
**Difficulty:** medium

The bisection method is applied to \(f(x)=x^2-5\) on the interval \([2,3]\). What is the first midpoint?

A. 2.0  
B. 2.25  
C. 2.5  
D. 2.75

**Correct option:** C

**Explanation:** The midpoint is \((2+3)/2=2.5\).

## Question 07 — Updating a bisection interval
**Difficulty:** medium

For \(f(x)=x^2-5\) on \([2,3]\), the first midpoint is \(2.5\). Which interval remains after this first bisection?

A. \([2,2.5]\)  
B. \([2.5,3]\)  
C. \([2,3]\)  
D. \([2.25,2.5]\)

**Correct option:** A

**Explanation:** \(f(2)=-1\) and \(f(2.5)=1.25\), so the sign change is on \([2,2.5]\). The root is retained in that half-interval.

## Question 08 — Second bisection midpoint
**Difficulty:** medium

After Question 07, the retained interval is \([2,2.5]\). What is the next midpoint, and what is the sign of \(f\) there for \(f(x)=x^2-5\)?

A. 2.125; negative  
B. 2.25; positive  
C. 2.5; positive  
D. 2.75; positive

**Correct option:** B

**Explanation:** The next midpoint is \((2+2.5)/2=2.25\). Then \(f(2.25)=2.25^2-5=5.0625-5=0.0625\), which is positive. The next retained interval would therefore be \([2,2.25]\).

## Question 09 — Newton–Raphson iteration
**Difficulty:** medium

Use one Newton–Raphson iteration for \(f(x)=x^2-3\), starting from \(x_0=2\). What is \(x_1\)?

A. 1.25  
B. 1.5  
C. 1.75  
D. 2.25

**Correct option:** C

**Explanation:** The iteration is \(x_{n+1}=x_n-f(x_n)/f'(x_n)\). Here \(f(2)=1\) and \(f'(2)=4\), so \(x_1=2-1/4=1.75\).

## Question 10 — Bisection method condition
**Difficulty:** medium

For a continuous function on \([a,b]\), which condition guarantees at least one root in the interval and allows the bisection method to begin?

A. \(f(a)=f(b)\)  
B. \(f(a)f(b)<0\)  
C. \(f'(a)=f'(b)\)  
D. \(f(a)+f(b)=0\)

**Correct option:** B

**Explanation:** If a function is continuous on \([a,b]\) and its endpoint values have opposite signs, the Intermediate Value Theorem guarantees at least one root between them. The bisection method repeatedly halves this bracket.

## Source alignment and limitations
- The numerical root-finding questions use the bisection and Newton–Raphson methods covered in *Higher Engineering Mathematics*, Chapter 9, especially the iterative-method discussion and Newton–Raphson section.
- The Laplace questions use the elementary transform definitions and standard transforms covered in Chapters 61–63.
- The source textbook is a supporting reference, not an official FUTA course specification. The user-supplied MTS 201 outline remains the course-level scope guide.
- No Z-transform, Fourier or interpolation questions are included in this first batch because the corresponding source sections have not yet been inspected for this draft.
- All ten questions require structural validation and a separate mathematical review before publication.
