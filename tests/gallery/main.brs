' Replaces examples/gallery/source/main.brs in the tests: opens every page on every screen and prints its values.
sub Main()
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.SetMessagePort(port)
    scene = screen.CreateScene("GalleryScene")
    screen.Show()
    for page = 0 to 6
        for index = 0 to 4
            for each scale in [1.0, 1.6]
                scene.page = page
                scene.screenIndex = index
                scene.fontScale = scale
                print "GALLERY {""page"":"; page.ToStr(); ",""screen"":"; index.ToStr(); ",""font"":"; scale.ToStr(); ",""values"":"; scene.values; "}"
            end for
        end for
    end for
end sub
