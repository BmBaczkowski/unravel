
plot_func <- function(rho_means, rho_hpdi, OR_means, OR_hpdi, rho_betas_rope, ylim=c(0.3, .85)) {
    

    par(mar=c(3, 3, 1, 1),  
        mgp=c(3, 0.5, 0),
        tcl=-0.2,
        family='Helvetica',
        ps=10,  # Point size
        cex.axis=1,
        cex.lab=1,
        cex.main=1,  
        font.main=1)

    plot(
        x=.5,
        y=.5, 
        xlim=c(0.5,6.5),
        ylim=ylim,
        xlab="",
        ylab="",
        las=1, 
        type='n',
        yaxt='n',
        xaxt='n',
        bty="l")
    
    # title(
    #     # main=paste("Memory recognition\n(threshold model)"),
    #     line=1,
    #     cex.main=1.4,
    #     font.main=1
    #     )           

    # box(lwd=2, bty="l")

    #yticks
    ys = seq(.1, 1, by=.1)
    # ys = c(.2, .3, .4, .5, .6, .7)
    # ys = sort(c(ys, .54, .57, .49, .64, .41, .47))
    yticks = as.character(ys)
    axis(side=2, at=ys, labels=yticks, las=1, cex.axis=1,
        lwd=0, # line width, make 0 it does not overlap with the existing margin
        lwd.ticks=1) # width of the ticks so that they are visable
    title(ylab=expression(paste("Memory recognition (", rho, ")")), line=1.5, cex.lab=1.1)

    #xticks
    xs = rep(x=1:3, times=2)
    xticks = as.character(xs)
    axis(side=1, at=1:6, labels=NA, las=1, 
        lwd=0, # line width, make 0 it does not overlap with the existing margin
        lwd.ticks=1) # width of the ticks so that they are visable
    mtext(text=c("condition:", rep(c("CS-", "CS+"), times=3)), at=c(0.2, 1:6), side=1, line=0, cex=1)
    mtext(text=c("phase:", "pre-conditioning", "conditioning", "post-conditioning"), at=c(0.2, 1.5, 3.5, 5.5), side=1, line=1, cex=1)    

    # add legend
    legend("bottomleft", inset=c(0.05, 0.05),
        legend=c("mean [89% HPDI: LB, UB]", "mean per phase"),
        pch=c(19, NA), 
        lty=c(1, 2),
        lwd=c(1.2, 1.2),
        box.lty=0, 
        cex=.7
    )

    # plot the means + HPDI
    for (i in 1:6){
        points(x=i, y=rho_means[i], type='p', cex=1, pch=19, col=1)
        segments(x0=i, x1=i, y0=rho_hpdi[1,i], y1=rho_hpdi[2,i], lty=1, lwd=1.5, lend=0, col=1)
    }

    # add means per phase
    xd <- 0.2
    segments(x0=1-xd, x1=2+xd, y0=mean(rho_means[1:2]), y1=mean(rho_means[1:2]), lty=2, lwd=1.5, lend=0, col=1)
    segments(x0=3-xd, x1=4+xd, y0=mean(rho_means[3:4]), y1=mean(rho_means[3:4]), lty=2, lwd=1.5, lend=0, col=1)
    segments(x0=5-xd, x1=6+xd, y0=mean(rho_means[5:6]), y1=mean(rho_means[5:6]), lty=2, lwd=1.5, lend=0, col=1)


    # plot OR
    yv <- 0.75
    yd <- 0.02
    cex_labels <- 0.8
    segments(x0=1, x1=2, y0=yv, y1=yv, lty=1, lwd=1, lend=0, col=1)
    segments(x0=1, x1=1, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    segments(x0=2, x1=2, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    text(x=1.5, y=yv + 1.2 * strheight("P"), pos=3, cex = cex_labels, labels = paste0(
            "OR = ", 
            round(OR_means[4], 2), 
            " [", 
            round(OR_hpdi[1,4], 2), 
            ", ", 
            round(OR_hpdi[2,4], 2), 
            "]"
        ))
    text(x=1.5, y=yv, pos=3, labels = paste0("Pr(ROPE) = ", rho_betas_rope[4]), cex = cex_labels)


    segments(x0=3, x1=4, y0=yv, y1=yv, lty=1, lwd=1, lend=0, col=1)
    segments(x0=3, x1=3, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    segments(x0=4, x1=4, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    text(x=3.5, y=yv + 1.2 * strheight("P"), pos=3, cex = cex_labels, labels = paste0(
            "OR = ", 
            round(OR_means[5], 2), 
            " [", 
            round(OR_hpdi[1,5], 2), 
            ", ", 
            round(OR_hpdi[2,5], 2), 
            "]"
        ))
    text(x=3.5, y=yv, pos=3, labels = paste0("Pr(ROPE) = ", rho_betas_rope[5]), cex=cex_labels)


    segments(x0=5, x1=6, y0=yv, y1=yv, lty=1, lwd=1, lend=0, col=1)
    segments(x0=5, x1=5, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    segments(x0=6, x1=6, y0=yv, y1=yv-yd, lty=1, lwd=1, lend=0, col=1)
    text(x=5.5, y=yv + 1.2 * strheight("P"), pos=3, cex = cex_labels, labels = paste0(
            "OR = ", 
            round(OR_means[6], 2), 
            " [", 
            round(OR_hpdi[1,6], 2), 
            ", ", 
            round(OR_hpdi[2,6], 2), 
            "]"
        ))
    text(x=5.5, y=yv, pos=3, labels = paste0("Pr(ROPE) = ", rho_betas_rope[6]), cex=cex_labels)

}

